import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../core/config/app_env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../shared/models/product_models.dart';
import '../domain/ocr_label_parser.dart';
import '../domain/ocr_models.dart';

class OcrProcessingException implements Exception {
  const OcrProcessingException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Hybrid OCR service combining backend Gemini Vision multimodal extraction
/// with fast on-device ML Kit text recognition as an automatic offline fallback.
class MlKitOcrService {
  MlKitOcrService({OcrLabelParser? parser})
      : _parser = parser ?? const OcrLabelParser();

  final OcrLabelParser _parser;

  bool get isMlKitSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  /// Extracts full structured product label fields using Backend AI Vision
  /// when enabled and connected, falling back automatically to on-device ML Kit.
  Future<OcrParsedLabel> extractWithBackendOrLocal({
    required String filePath,
    required ProductCategory category,
    required ApiClient apiClient,
    required NetworkInfo networkInfo,
    bool useBackendAi = true,
    String preferredLanguage = 'English',
    String scanMethod = 'Camera Scan',
    bool preferDevanagari = false,
  }) async {
    final sourceFile = File(filePath);
    if (!await sourceFile.exists()) {
      throw const OcrProcessingException('Selected image file was not found.');
    }

    final rawBytes = await sourceFile.readAsBytes();
    final inspection = await compute(_inspectAndOrientImage, rawBytes);
    if (!inspection.isValid) {
      throw const OcrProcessingException(
        'Unsupported or corrupted image file. Please select a clear JPEG or PNG photo.',
      );
    }

    final processedPath = await _prepareCrispImage(
      filePath,
      inspection.normalizedJpegBytes ?? rawBytes,
    );

    // Run lightweight on-device ML Kit in parallel/beforehand as both an extra
    // hint for Gemini Vision and an instant offline fallback.
    String mlkitRaw = '';
    List<OcrTextBlockInfo> mlkitBlocks = const [];
    if (isMlKitSupportedPlatform) {
      final local = await _runMlKitRecognition(
        processedPath: processedPath,
        preferDevanagari: preferDevanagari,
      );
      mlkitRaw = local.$1;
      mlkitBlocks = local.$2;
    }

    if (useBackendAi &&
        AppEnv.enableBackendSync &&
        await networkInfo.isConnected) {
      try {
        final uploadBytes = await File(processedPath).readAsBytes();
        final base64Img = base64Encode(uploadBytes);
        final resp = await apiClient.post<Map<String, dynamic>>(
          '/scans/extract-image',
          data: {
            'image_base64': base64Img,
            'mime_type': 'image/jpeg',
            'category_hint': category.name,
            'mlkit_raw_text': mlkitRaw,
            'preferred_language': preferredLanguage,
          },
          receiveTimeout: const Duration(seconds: 35),
          sendTimeout: const Duration(seconds: 25),
        );

        final data = resp.data;
        if (data != null) {
          return _fromBackendResponse(
            data: data,
            fallbackCategory: category,
            blocks: mlkitBlocks,
            imagePath: processedPath,
            inspectionWarnings: inspection.warnings,
          );
        }
      } catch (_) {
        // Fall through smoothly to on-device ML Kit fallback below.
      }
    }

    if (!isMlKitSupportedPlatform) {
      return OcrParsedLabel(
        rawText: mlkitRaw,
        category: category,
        confidence: 0.45,
        blocks: mlkitBlocks,
        imagePath: processedPath,
        qualityWarnings: [
          ...inspection.warnings,
          'AI backend unreachable — verify or enter package fields below.',
        ],
        scanMethod: '$scanMethod (Manual Assist)',
      );
    }

    if (mlkitRaw.trim().isEmpty) {
      return OcrParsedLabel(
        rawText: '',
        category: category,
        confidence: 0.25,
        imagePath: processedPath,
        qualityWarnings: [
          ...inspection.warnings,
          'No readable text detected offline. Retake in bright lighting, enter manually, or enable AI Backend in Settings.',
        ],
        scanMethod: '$scanMethod (On-Device OCR)',
      );
    }

    return _parser.parse(
      rawText: mlkitRaw,
      category: category,
      blocks: mlkitBlocks,
      imagePath: processedPath,
      qualityWarnings: [
        ...inspection.warnings,
        if (useBackendAi)
          'Using on-device OCR fallback (AI backend server not reachable).',
      ],
      scanMethod: '$scanMethod (On-Device OCR)',
    );
  }

  Future<OcrParsedLabel> processImageFile({
    required String filePath,
    required ProductCategory category,
    String scanMethod = 'Camera OCR',
    bool preferDevanagari = false,
  }) async {
    if (!isMlKitSupportedPlatform) {
      throw const OcrProcessingException(
        'On-device ML Kit text recognition runs on Android and iOS devices. Use manual label entry or sample scans on desktop/web.',
      );
    }

    final sourceFile = File(filePath);
    if (!await sourceFile.exists()) {
      throw const OcrProcessingException('Selected image file was not found.');
    }

    final bytes = await sourceFile.readAsBytes();
    final inspection = await compute(_inspectAndOrientImage, bytes);
    if (!inspection.isValid) {
      throw const OcrProcessingException(
        'Unsupported or corrupted image file. Please select a clear JPEG or PNG photo.',
      );
    }

    final processedPath = await _prepareCrispImage(
      filePath,
      inspection.normalizedJpegBytes ?? bytes,
    );

    final recognized = await _runMlKitRecognition(
      processedPath: processedPath,
      preferDevanagari: preferDevanagari,
    );

    if (recognized.$1.trim().isEmpty) {
      return OcrParsedLabel(
        rawText: '',
        category: category,
        confidence: 0.25,
        imagePath: processedPath,
        qualityWarnings: [
          ...inspection.warnings,
          'No readable text detected. Try closer framing and even lighting, or type ingredients manually.',
        ],
        scanMethod: scanMethod,
      );
    }

    return _parser.parse(
      rawText: recognized.$1,
      category: category,
      blocks: recognized.$2,
      imagePath: processedPath,
      qualityWarnings: inspection.warnings,
      scanMethod: scanMethod,
    );
  }

  Future<(String, List<OcrTextBlockInfo>)> _runMlKitRecognition({
    required String processedPath,
    bool preferDevanagari = false,
  }) async {
    final recognizer = TextRecognizer(
      script: preferDevanagari
          ? TextRecognitionScript.devanagiri
          : TextRecognitionScript.latin,
    );
    try {
      final inputImage = InputImage.fromFilePath(processedPath);
      final recognized = await recognizer.processImage(inputImage);
      final blocks = recognized.blocks
          .map(
            (b) => OcrTextBlockInfo(
              text: b.text,
              recognizedLanguages: b.recognizedLanguages,
            ),
          )
          .toList();
      return (recognized.text, blocks);
    } catch (_) {
      return ('', const <OcrTextBlockInfo>[]);
    } finally {
      await recognizer.close();
    }
  }

  OcrParsedLabel _fromBackendResponse({
    required Map<String, dynamic> data,
    required ProductCategory fallbackCategory,
    required List<OcrTextBlockInfo> blocks,
    required String imagePath,
    required List<String> inspectionWarnings,
  }) {
    final catRaw = data['category']?.toString() ?? '';
    final resolvedCategory = ProductCategory.values.firstWhere(
      (c) => c.name.toLowerCase() == catRaw.toLowerCase(),
      orElse: () => fallbackCategory,
    );
    final nutrition =
        data['nutrition'] is Map ? data['nutrition'] as Map : const <String, dynamic>{};
    double? asDouble(dynamic v) =>
        v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '');

    final backendWarnings = (data['quality_warnings'] as List? ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return OcrParsedLabel(
      rawText: data['raw_label_text']?.toString() ?? '',
      category: resolvedCategory,
      confidence:
          (asDouble(data['confidence']) ?? 0.92).clamp(0.0, 1.0),
      blocks: blocks,
      imagePath: imagePath,
      productName: data['product_name']?.toString() ?? '',
      manufacturer: data['manufacturer']?.toString() ?? '',
      ingredients: (data['ingredients'] as List? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      allergens: (data['allergens'] as List? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      servingSize: nutrition['serving_size']?.toString(),
      caloriesKcal: asDouble(nutrition['energy_kcal']),
      carbsG: asDouble(nutrition['carbs_g']),
      sugarG: asDouble(nutrition['sugar_g']),
      addedSugarG: asDouble(nutrition['added_sugar_g']),
      proteinG: asDouble(nutrition['protein_g']),
      totalFatG: asDouble(nutrition['fat_g']),
      saturatedFatG: asDouble(nutrition['saturated_fat_g']),
      sodiumMg: asDouble(nutrition['sodium_mg']),
      fiberG: asDouble(nutrition['fiber_g']),
      expiryDate: _parseFlexibleDate(data['expiry_date']?.toString()),
      manufacturingDate:
          _parseFlexibleDate(data['manufacturing_date']?.toString()),
      batchNumber: data['batch_number']?.toString(),
      activeIngredients: (data['active_ingredients'] as List? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      strength: data['strength']?.toString() ?? '',
      dosageInstructions: data['dosage_instructions']?.toString() ?? '',
      cosmeticWarnings: data['cosmetic_warnings']?.toString() ?? '',
      usageInstructions: data['usage_instructions']?.toString() ?? '',
      qualityWarnings: [...inspectionWarnings, ...backendWarnings],
      scanMethod: 'JeevanCheck AI Vision',
    );
  }

  DateTime? _parseFlexibleDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim();
    final iso = DateTime.tryParse(clean);
    if (iso != null) return iso;
    final slash = RegExp(r'^(\d{1,2})[/\-\.](\d{2,4})$').firstMatch(clean);
    if (slash != null) {
      final m = int.tryParse(slash.group(1) ?? '');
      var y = int.tryParse(slash.group(2) ?? '');
      if (m != null && y != null && m >= 1 && m <= 12) {
        if (y < 100) y += 2000;
        return DateTime(y, m, 28);
      }
    }
    return null;
  }

  Future<String> _prepareCrispImage(
    String filePath,
    Uint8List fallbackBytes,
  ) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/jc_ocr_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        targetPath,
        quality: 86,
        minWidth: 1600,
        minHeight: 1600,
        autoCorrectionAngle: true,
      );
      if (result != null) return result.path;
      final out = File(targetPath);
      await out.writeAsBytes(fallbackBytes);
      return out.path;
    } catch (_) {
      return filePath;
    }
  }
}

class _ImageInspectionResult {
  const _ImageInspectionResult({
    required this.isValid,
    this.warnings = const [],
    this.normalizedJpegBytes,
  });

  final bool isValid;
  final List<String> warnings;
  final Uint8List? normalizedJpegBytes;
}

_ImageInspectionResult _inspectAndOrientImage(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    return const _ImageInspectionResult(isValid: false);
  }
  final oriented = img.bakeOrientation(decoded);
  final warnings = <String>[];
  if (oriented.width < 320 || oriented.height < 320) {
    warnings.add('Low-resolution photo detected; check extracted text carefully.');
  }
  final resized = (oriented.width > 1600 || oriented.height > 1600)
      ? img.copyResize(
          oriented,
          width: oriented.width >= oriented.height ? 1600 : null,
          height: oriented.height > oriented.width ? 1600 : null,
        )
      : oriented;
  final jpg = Uint8List.fromList(img.encodeJpg(resized, quality: 86));
  return _ImageInspectionResult(
    isValid: true,
    warnings: warnings,
    normalizedJpegBytes: jpg,
  );
}

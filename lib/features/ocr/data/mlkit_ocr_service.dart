import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../../shared/models/product_models.dart';
import '../domain/ocr_label_parser.dart';
import '../domain/ocr_models.dart';

class OcrProcessingException implements Exception {
  const OcrProcessingException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// On-device ML Kit OCR service with background image validation,
/// compression, and structured label parsing.
class MlKitOcrService {
  MlKitOcrService({OcrLabelParser? parser})
      : _parser = parser ?? const OcrLabelParser();

  final OcrLabelParser _parser;

  bool get isMlKitSupportedPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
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
    final inspection = await compute(_inspectImageBytes, bytes);
    if (!inspection.isValid) {
      throw const OcrProcessingException(
        'Unsupported or corrupted image file. Please select a clear JPEG or PNG photo.',
      );
    }

    final processedPath = await _compressIfNeeded(filePath, bytes.length);

    final recognizer = TextRecognizer(
      script: preferDevanagari
          ? TextRecognitionScript.devanagiri
          : TextRecognitionScript.latin,
    );

    try {
      final inputImage = InputImage.fromFilePath(processedPath);
      final recognized = await recognizer.processImage(inputImage);

      if (recognized.text.trim().isEmpty) {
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

      final blocks = recognized.blocks
          .map(
            (b) => OcrTextBlockInfo(
              text: b.text,
              recognizedLanguages: b.recognizedLanguages,
            ),
          )
          .toList();

      return _parser.parse(
        rawText: recognized.text,
        category: category,
        blocks: blocks,
        imagePath: processedPath,
        qualityWarnings: inspection.warnings,
        scanMethod: scanMethod,
      );
    } finally {
      await recognizer.close();
    }
  }

  Future<String> _compressIfNeeded(String filePath, int byteLength) async {
    if (byteLength <= 1024 * 1024) return filePath;
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/jc_ocr_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        targetPath,
        quality: 84,
        minWidth: 1400,
        minHeight: 1400,
      );
      return result?.path ?? filePath;
    } catch (_) {
      return filePath;
    }
  }
}

class _ImageInspectionResult {
  const _ImageInspectionResult({
    required this.isValid,
    this.warnings = const [],
  });

  final bool isValid;
  final List<String> warnings;
}

_ImageInspectionResult _inspectImageBytes(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    return const _ImageInspectionResult(isValid: false);
  }
  final warnings = <String>[];
  if (decoded.width < 320 || decoded.height < 320) {
    warnings.add('Low-resolution photo detected; check extracted text carefully.');
  }
  return _ImageInspectionResult(isValid: true, warnings: warnings);
}

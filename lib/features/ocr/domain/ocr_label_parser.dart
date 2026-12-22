import '../../../shared/models/product_models.dart';
import 'ocr_models.dart';

/// Pure Dart parser converting raw ML Kit OCR text into structured
/// JeevanCheck product label fields without inventing missing values.
class OcrLabelParser {
  const OcrLabelParser();

  OcrParsedLabel parse({
    required String rawText,
    required ProductCategory category,
    List<OcrTextBlockInfo> blocks = const [],
    String? imagePath,
    List<String> qualityWarnings = const [],
    String scanMethod = 'ML Kit OCR',
  }) {
    final cleaned = rawText.trim();
    final lines = cleaned
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final warnings = List<String>.from(qualityWarnings);
    if (cleaned.length < 18) {
      warnings.add(
        'Very little text detected. Retake in bright lighting or edit manually.',
      );
    }

    final productName = _extractProductName(lines);
    final manufacturer = _extractManufacturer(cleaned);
    final ingredients = _extractIngredients(cleaned);
    final allergens = _extractAllergens(cleaned);
    final servingSize = _extractServingSize(cleaned);

    final calories = _extractMetric(cleaned, [
      r'(?:energy|calories)\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*(?:kcal|cal)?',
      r'(\d+(?:\.\d+)?)\s*kcal',
    ]);
    final carbs = _extractMetric(cleaned, [
      r'(?:total\s+)?carbohydrate[s]?\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final sugar = _extractMetric(cleaned, [
      r'(?:total\s+)?sugar[s]?\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final addedSugar = _extractMetric(cleaned, [
      r'(?:incl(?:uding)?\.?\s*)?added\s+sugar[s]?\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final protein = _extractMetric(cleaned, [
      r'protein\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final totalFat = _extractMetric(cleaned, [
      r'(?:total\s+)?fat\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final satFat = _extractMetric(cleaned, [
      r'saturated\s+fat[s]?\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);
    final sodium = _extractMetric(cleaned, [
      r'sodium\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*(?:mg)?',
    ]);
    final fiber = _extractMetric(cleaned, [
      r'(?:dietary\s+)?fib(?:er|re)\s*(?:\([^)]*\))?\s*[:\|\-]?\s*(\d+(?:\.\d+)?)\s*g?',
    ]);

    final expiry = _extractDate(
      cleaned,
      [r'(?:exp(?:iry)?|use\s+by|best\s+before)\s*[:\.\-]?\s*([0-9]{1,2}[/\-\.][0-9]{2,4}|[a-z]{3,9}\s+[0-9]{4})'],
    );
    final mfg = _extractDate(
      cleaned,
      [r'(?:mfg|mfd|manufactured|pkd)\s*[:\.\-]?\s*([0-9]{1,2}[/\-\.][0-9]{2,4}|[a-z]{3,9}\s+[0-9]{4})'],
    );
    final batch = _extractMatch(
      cleaned,
      r'(?:batch(?:\s+no\.?)?|lot(?:\s+no\.?)?)\s*[:\.\-]?\s*([a-z0-9\-\/]{3,20})',
    );

    final activeIngredients = category == ProductCategory.medicines
        ? _extractActiveIngredients(cleaned, ingredients)
        : const <String>[];
    final strength = category == ProductCategory.medicines
        ? (_extractMatch(
                cleaned,
                r'(\d+(?:\.\d+)?\s*(?:mg|mcg|iu|%)(?:\s*/\s*\d*\s*(?:ml|g|tablet|cap))?)',
              ) ??
            _extractMatch(
              cleaned,
              r'(\d+(?:\.\d+)?\s*(?:ml|g)(?:\s*/\s*\d*\s*ml)?)',
            ) ??
            '')
        : '';
    final dosage = category == ProductCategory.medicines
        ? (_extractSectionLine(cleaned, ['dosage', 'directions', 'dose']) ?? '')
        : '';

    final cosmeticWarnings = category == ProductCategory.cosmetics ||
            category == ProductCategory.personalCare
        ? (_extractSectionLine(cleaned, ['warning', 'caution']) ?? '')
        : '';
    final usage = category == ProductCategory.cosmetics ||
            category == ProductCategory.personalCare
        ? (_extractSectionLine(cleaned, ['directions', 'how to use', 'usage']) ??
            '')
        : '';

    final confidence = _estimateConfidence(
      rawLength: cleaned.length,
      hasIngredients: ingredients.isNotEmpty,
      hasNutrition: calories != null || sugar != null || sodium != null,
      warningCount: warnings.length,
    );

    return OcrParsedLabel(
      rawText: cleaned,
      category: category,
      confidence: confidence,
      blocks: blocks,
      imagePath: imagePath,
      productName: productName,
      manufacturer: manufacturer,
      ingredients: ingredients,
      allergens: allergens,
      servingSize: servingSize,
      caloriesKcal: calories,
      carbsG: carbs,
      sugarG: sugar,
      addedSugarG: addedSugar,
      proteinG: protein,
      totalFatG: totalFat,
      saturatedFatG: satFat,
      sodiumMg: sodium,
      fiberG: fiber,
      expiryDate: expiry,
      manufacturingDate: mfg,
      batchNumber: batch,
      activeIngredients: activeIngredients,
      strength: strength,
      dosageInstructions: dosage,
      cosmeticWarnings: cosmeticWarnings,
      usageInstructions: usage,
      qualityWarnings: warnings,
      scanMethod: scanMethod,
    );
  }

  String _extractProductName(List<String> lines) {
    final skipPattern = RegExp(
      r'^(?:ingredients|ingr|nutrition|nutritional|composition|mfg|mfd|exp|expiry|best\s+before|batch|lot|fssai|lic\.?\s*no|mrp|net\s+wt|net\s+qty|weight|manufactured|marketed|packaged|contains|store\s+in|serving\s+size|[\d\s\-\/]+)$',
      caseSensitive: false,
    );
    for (final line in lines) {
      final lower = line.toLowerCase();
      if (!skipPattern.hasMatch(lower) &&
          !lower.startsWith('ingredients') &&
          !lower.startsWith('nutrition') &&
          !lower.startsWith('fssai') &&
          !lower.startsWith('lic.') &&
          !lower.startsWith('mrp') &&
          !lower.startsWith('net wt') &&
          !lower.startsWith('mfg') &&
          !lower.startsWith('exp') &&
          line.length >= 3) {
        return line;
      }
    }
    return '';
  }

  String _extractManufacturer(String text) {
    return _extractMatch(
          text,
          r'(?:manufactured\s+by|mktd\.?\s*by|brand|marketed\s+by)\s*[:\-]?\s*([^\n\.]{3,60})',
        ) ??
        '';
  }

  List<String> _extractIngredients(String text) {
    final regex = RegExp(
      r'(?:ingredients|ingr\.?|composition|each\s+\w+\s+contains|contains)\s*(?:\([^)]*\))?\s*[:\-]\s*([^\n]+(?:\n(?!(?:nutrition|nutritional|allergen|storage|mfg|exp|directions|warning|mrp|fssai|net\s+wt))[^\n]+)*)',
      caseSensitive: false,
    );
    final match = regex.firstMatch(text);
    if (match == null) return const [];
    final block = match.group(1) ?? '';
    return block
        .replaceAll('\n', ' ')
        .split(RegExp(r'[,;]'))
        .map((e) => e.replaceAll(RegExp(r'\.$'), '').trim())
        .where((e) => e.length >= 2)
        .toList();
  }

  List<String> _extractAllergens(String text) {
    final regex = RegExp(
      r'(?:allergen\s*(?:info|information|advice)?|contains|may\s+contain)\s*[:\-]?\s*([^\n\.]+)',
      caseSensitive: false,
    );
    final prefixStrip = RegExp(
      r'^(?:may\s+contain|contains)\s*[:\-]?\s*',
      caseSensitive: false,
    );
    final found = <String>{};
    for (final match in regex.allMatches(text)) {
      final chunk = (match.group(1) ?? '').replaceFirst(prefixStrip, '');
      for (final part in chunk.split(RegExp(r'[,;&]'))) {
        final cleaned = part.replaceFirst(prefixStrip, '').trim();
        if (cleaned.length >= 3 && cleaned.length <= 40) {
          found.add(cleaned);
        }
      }
    }
    return found.toList();
  }

  List<String> _extractActiveIngredients(
    String text,
    List<String> fallbackIngredients,
  ) {
    final match = RegExp(
      r'(?:active\s+ingredients?|composition|each\s+\w+\s+contains)\s*[:\-]?\s*([^\n]+)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match != null) {
      final items = (match.group(1) ?? '')
          .split(RegExp(r'[,;]'))
          .map((e) => e.trim())
          .where((e) => e.length >= 2)
          .toList();
      if (items.isNotEmpty) return items;
    }
    return fallbackIngredients;
  }

  String? _extractServingSize(String text) {
    return _extractMatch(
      text,
      r'serving\s+size\s*[:\-]?\s*([^\n]{2,35})',
    );
  }

  String? _extractSectionLine(String text, List<String> keywords) {
    for (final kw in keywords) {
      final match = RegExp(
        '$kw\\s*[:\\-]?\\s*([^\\n]{4,140})',
        caseSensitive: false,
      ).firstMatch(text);
      if (match != null) return match.group(1)?.trim();
    }
    return null;
  }

  double? _extractMetric(String text, List<String> patterns) {
    for (final pat in patterns) {
      final match = RegExp(pat, caseSensitive: false).firstMatch(text);
      if (match != null) {
        final parsed = double.tryParse(match.group(1) ?? '');
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  String? _extractMatch(String text, String pattern) {
    final match = RegExp(pattern, caseSensitive: false).firstMatch(text);
    return match?.group(1)?.trim();
  }

  DateTime? _extractDate(String text, List<String> patterns) {
    for (final pat in patterns) {
      final raw = _extractMatch(text, pat);
      if (raw == null) continue;
      final slash = RegExp(r'^(\d{1,2})[/\-\.](\d{2,4})$').firstMatch(raw);
      if (slash != null) {
        final m = int.tryParse(slash.group(1) ?? '');
        var y = int.tryParse(slash.group(2) ?? '');
        if (m != null && y != null && m >= 1 && m <= 12) {
          if (y < 100) y += 2000;
          return DateTime(y, m, 28);
        }
      }
    }
    return null;
  }

  double _estimateConfidence({
    required int rawLength,
    required bool hasIngredients,
    required bool hasNutrition,
    required int warningCount,
  }) {
    var score = 0.45;
    if (rawLength > 40) score += 0.15;
    if (rawLength > 120) score += 0.1;
    if (hasIngredients) score += 0.18;
    if (hasNutrition) score += 0.1;
    score -= warningCount * 0.12;
    return score.clamp(0.25, 0.96);
  }
}

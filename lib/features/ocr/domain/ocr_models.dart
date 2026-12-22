import 'package:equatable/equatable.dart';

import '../../../shared/models/product_models.dart';

class OcrTextBlockInfo extends Equatable {
  const OcrTextBlockInfo({
    required this.text,
    this.recognizedLanguages = const [],
  });

  final String text;
  final List<String> recognizedLanguages;

  @override
  List<Object?> get props => [text, recognizedLanguages];
}

class OcrParsedLabel extends Equatable {
  const OcrParsedLabel({
    required this.rawText,
    required this.category,
    required this.confidence,
    this.blocks = const [],
    this.imagePath,
    this.productName = '',
    this.manufacturer = '',
    this.ingredients = const [],
    this.allergens = const [],
    this.servingSize,
    this.caloriesKcal,
    this.carbsG,
    this.sugarG,
    this.addedSugarG,
    this.proteinG,
    this.totalFatG,
    this.saturatedFatG,
    this.sodiumMg,
    this.fiberG,
    this.expiryDate,
    this.manufacturingDate,
    this.batchNumber,
    this.activeIngredients = const [],
    this.strength = '',
    this.dosageInstructions = '',
    this.cosmeticWarnings = '',
    this.usageInstructions = '',
    this.qualityWarnings = const [],
    this.scanMethod = 'On-Device OCR',
  });

  final String rawText;
  final ProductCategory category;
  final double confidence;
  final List<OcrTextBlockInfo> blocks;
  final String? imagePath;
  final String productName;
  final String manufacturer;
  final List<String> ingredients;
  final List<String> allergens;
  final String? servingSize;
  final double? caloriesKcal;
  final double? carbsG;
  final double? sugarG;
  final double? addedSugarG;
  final double? proteinG;
  final double? totalFatG;
  final double? saturatedFatG;
  final double? sodiumMg;
  final double? fiberG;
  final DateTime? expiryDate;
  final DateTime? manufacturingDate;
  final String? batchNumber;
  final List<String> activeIngredients;
  final String strength;
  final String dosageInstructions;
  final String cosmeticWarnings;
  final String usageInstructions;
  final List<String> qualityWarnings;
  final String scanMethod;

  bool get requiresManualReview =>
      confidence < 0.75 || ingredients.isEmpty || qualityWarnings.isNotEmpty;

  Map<String, dynamic> toStructuredJson() {
    return {
      'product_name': productName,
      'manufacturer': manufacturer,
      'category': category.name,
      'ingredients': ingredients,
      'allergens': allergens,
      'nutrition': {
        if (servingSize != null) 'serving_size': servingSize,
        if (caloriesKcal != null) 'energy_kcal': caloriesKcal,
        if (carbsG != null) 'carbs_g': carbsG,
        if (sugarG != null) 'sugar_g': sugarG,
        if (addedSugarG != null) 'added_sugar_g': addedSugarG,
        if (proteinG != null) 'protein_g': proteinG,
        if (totalFatG != null) 'fat_g': totalFatG,
        if (saturatedFatG != null) 'saturated_fat_g': saturatedFatG,
        if (sodiumMg != null) 'sodium_mg': sodiumMg,
        if (fiberG != null) 'fiber_g': fiberG,
      },
      'expiry_date': expiryDate?.toIso8601String(),
      'manufacturing_date': manufacturingDate?.toIso8601String(),
      'batch_number': batchNumber,
      if (activeIngredients.isNotEmpty) 'active_ingredients': activeIngredients,
      if (strength.isNotEmpty) 'strength': strength,
      if (dosageInstructions.isNotEmpty)
        'dosage_instructions': dosageInstructions,
      if (cosmeticWarnings.isNotEmpty) 'warnings': cosmeticWarnings,
      if (usageInstructions.isNotEmpty) 'usage_instructions': usageInstructions,
      'ocr_confidence': confidence,
      'raw_label_text': rawText,
    };
  }

  Product toProduct({String? idOverride}) {
    final now = DateTime.now();
    final hasAnyNutrition = caloriesKcal != null ||
        carbsG != null ||
        sugarG != null ||
        sodiumMg != null ||
        proteinG != null ||
        totalFatG != null;

    final missing = <String>[];
    if (ingredients.isEmpty) missing.add('Ingredients list');
    if ((category == ProductCategory.food ||
            category == ProductCategory.beverages) &&
        !hasAnyNutrition) {
      missing.add('Nutrition facts panel');
    }
    if (expiryDate == null) missing.add('Expiry date stamp');

    final guidanceParts = <String>[
      if (dosageInstructions.isNotEmpty) 'Package Dosage: $dosageInstructions',
      if (strength.isNotEmpty) 'Strength: $strength',
      if (usageInstructions.isNotEmpty) 'Usage: $usageInstructions',
      if (cosmeticWarnings.isNotEmpty) 'Warnings: $cosmeticWarnings',
    ];

    return Product(
      id: idOverride ?? 'ocr_${now.millisecondsSinceEpoch}',
      name: productName.trim().isEmpty ? 'Scanned Product' : productName.trim(),
      brand: manufacturer.trim().isEmpty
          ? 'Label Capture (Unverified Brand)'
          : manufacturer.trim(),
      category: category,
      visualShape: switch (category) {
        ProductCategory.food => ProductVisualShape.trailMixPouch,
        ProductCategory.beverages => ProductVisualShape.juiceCarton,
        ProductCategory.medicines => ProductVisualShape.blisterPack,
        ProductCategory.cosmetics => ProductVisualShape.moisturizerJar,
        ProductCategory.personalCare => ProductVisualShape.shampooBottle,
      },
      barcode: '',
      summary: rawText.trim().isEmpty
          ? 'User-verified product label scan.'
          : rawText.trim().split('\n').take(2).join(' '),
      ingredientIds: const [],
      rawIngredientLabels: ingredients,
      additives: const [],
      nutrition: hasAnyNutrition
          ? NutritionFacts(
              servingSizeText: servingSize ?? 'Per label',
              caloriesPerServing: caloriesKcal,
              carbsPerServingG: carbsG,
              sugarPerServingG: sugarG,
              sodiumPerServingMg: sodiumMg,
              saturatedFatPerServingG: saturatedFatG,
              totalFatPerServingG: totalFatG,
              proteinPerServingG: proteinG,
              fiberPerServingG: fiberG,
              isComplete: sugarG != null && sodiumMg != null,
            )
          : null,
      expiryInfo: ExpiryInfo(
        manufacturedDate: manufacturingDate,
        expiryDate: expiryDate,
        batchNumber: batchNumber,
        ocrDetected: expiryDate != null || batchNumber != null,
        ocrConfidence: confidence,
      ),
      missingInformation: missing,
      usageGuidance:
          guidanceParts.isEmpty ? null : guidanceParts.join(' • '),
      dataSource: scanMethod,
      lastUpdated: now,
      verificationStatus: DataVerificationStatus.communityUnverified,
      ocrConfidence: confidence,
    );
  }

  @override
  List<Object?> get props => [
        rawText,
        category,
        confidence,
        blocks,
        imagePath,
        productName,
        manufacturer,
        ingredients,
        allergens,
        servingSize,
        caloriesKcal,
        carbsG,
        sugarG,
        addedSugarG,
        proteinG,
        totalFatG,
        saturatedFatG,
        sodiumMg,
        fiberG,
        expiryDate,
        manufacturingDate,
        batchNumber,
        activeIngredients,
        strength,
        dosageInstructions,
        cosmeticWarnings,
        usageInstructions,
        qualityWarnings,
        scanMethod,
      ];
}

import 'package:equatable/equatable.dart';

enum ProductCategory {
  food('Food', 'Food & Snacks'),
  beverages('Beverages', 'Beverages & Drinks'),
  medicines('Medicines', 'OTC & Medicines'),
  cosmetics('Cosmetics', 'Skincare & Sun Care'),
  personalCare('Personal Care', 'Personal Care');

  const ProductCategory(this.label, this.displayTitle);

  final String label;
  final String displayTitle;
}

enum ProductVisualShape {
  chocolateBar,
  biscuitPack,
  noodleBowl,
  juiceCarton,
  cerealBox,
  chipsBag,
  trailMixPouch,
  rehydrationBottle,
  sodaCan,
  energyCan,
  dairyBottle,
  syrupBottle,
  blisterPack,
  antacidBottle,
  gummyJar,
  sunscreenTube,
  moisturizerJar,
  faceWashTube,
  shampooBottle,
  powderCanister,
}

enum DataVerificationStatus {
  demoVerified('Demo Verified Label'),
  manufacturerDemo('Sample Brand Submission'),
  communityUnverified('Simulated User OCR (Unverified)'),
  incomplete('Incomplete Label Data');

  const DataVerificationStatus(this.label);

  final String label;
}

enum IngredientConcernLevel {
  low('Low Concern'),
  moderate('Moderate Note'),
  elevated('Notable Concern');

  const IngredientConcernLevel(this.label);

  final String label;
}

class IngredientInfo extends Equatable {
  const IngredientInfo({
    required this.id,
    required this.name,
    required this.simpleExplanation,
    required this.purpose,
    required this.concernLevel,
    required this.concerns,
    required this.evidenceSource,
    this.aliases = const [],
    this.allergenTags = const [],
    this.isAnimalDerived = false,
    this.isGlutenSource = false,
    this.isCaffeineSource = false,
    this.pregnancyCaution = false,
    this.childCaution = false,
    this.detailedGuidance = '',
  });

  final String id;
  final String name;
  final String simpleExplanation;
  final String purpose;
  final IngredientConcernLevel concernLevel;
  final List<String> concerns;
  final String evidenceSource;
  final List<String> aliases;
  final List<String> allergenTags;
  final bool isAnimalDerived;
  final bool isGlutenSource;
  final bool isCaffeineSource;
  final bool pregnancyCaution;
  final bool childCaution;
  final String detailedGuidance;

  @override
  List<Object?> get props => [
        id,
        name,
        simpleExplanation,
        purpose,
        concernLevel,
        concerns,
        evidenceSource,
        aliases,
        allergenTags,
        isAnimalDerived,
        isGlutenSource,
        isCaffeineSource,
        pregnancyCaution,
        childCaution,
        detailedGuidance,
      ];
}

class NutritionFacts extends Equatable {
  const NutritionFacts({
    this.servingSizeText,
    this.servingGramsOrMl,
    this.caloriesPerServing,
    this.carbsPerServingG,
    this.sugarPerServingG,
    this.sugarPer100G,
    this.sodiumPerServingMg,
    this.sodiumPer100Mg,
    this.saturatedFatPerServingG,
    this.saturatedFatPer100G,
    this.totalFatPerServingG,
    this.totalFatPer100G,
    this.proteinPerServingG,
    this.fiberPerServingG,
    this.caffeinePerServingMg,
    this.isComplete = true,
  });

  final String? servingSizeText;
  final double? servingGramsOrMl;
  final double? caloriesPerServing;
  final double? carbsPerServingG;
  final double? sugarPerServingG;
  final double? sugarPer100G;
  final double? sodiumPerServingMg;
  final double? sodiumPer100Mg;
  final double? saturatedFatPerServingG;
  final double? saturatedFatPer100G;
  final double? totalFatPerServingG;
  final double? totalFatPer100G;
  final double? proteinPerServingG;
  final double? fiberPerServingG;
  final double? caffeinePerServingMg;
  final bool isComplete;

  bool get hasAnyNutrition =>
      caloriesPerServing != null ||
      carbsPerServingG != null ||
      sugarPerServingG != null ||
      sugarPer100G != null ||
      sodiumPerServingMg != null ||
      sodiumPer100Mg != null ||
      totalFatPerServingG != null;

  @override
  List<Object?> get props => [
        servingSizeText,
        servingGramsOrMl,
        caloriesPerServing,
        carbsPerServingG,
        sugarPerServingG,
        sugarPer100G,
        sodiumPerServingMg,
        sodiumPer100Mg,
        saturatedFatPerServingG,
        saturatedFatPer100G,
        totalFatPerServingG,
        totalFatPer100G,
        proteinPerServingG,
        fiberPerServingG,
        caffeinePerServingMg,
        isComplete,
      ];
}

class ProductClaim extends Equatable {
  const ProductClaim({
    required this.claimText,
    required this.contextNote,
    required this.needsVerification,
  });

  final String claimText;
  final String contextNote;
  final bool needsVerification;

  @override
  List<Object?> get props => [claimText, contextNote, needsVerification];
}

class ExpiryInfo extends Equatable {
  const ExpiryInfo({
    this.manufacturedDate,
    this.expiryDate,
    this.batchNumber,
    this.ocrDetected = true,
    this.ocrConfidence = 0.92,
  });

  final DateTime? manufacturedDate;
  final DateTime? expiryDate;
  final String? batchNumber;
  final bool ocrDetected;
  final double ocrConfidence;

  @override
  List<Object?> get props => [
        manufacturedDate,
        expiryDate,
        batchNumber,
        ocrDetected,
        ocrConfidence,
      ];
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.visualShape,
    required this.barcode,
    required this.summary,
    required this.ingredientIds,
    required this.rawIngredientLabels,
    required this.additives,
    required this.dataSource,
    required this.lastUpdated,
    required this.verificationStatus,
    required this.ocrConfidence,
    this.nutrition,
    this.expiryInfo,
    this.claims = const [],
    this.missingInformation = const [],
    this.usageGuidance,
    this.isPopular = false,
    this.demoNoticeBatch,
    this.accentHex = 0xFF168B68,
  });

  final String id;
  final String name;
  final String brand;
  final ProductCategory category;
  final ProductVisualShape visualShape;
  final String barcode;
  final String summary;
  final List<String> ingredientIds;
  final List<String> rawIngredientLabels;
  final List<String> additives;
  final String dataSource;
  final DateTime lastUpdated;
  final DataVerificationStatus verificationStatus;
  final double ocrConfidence;
  final NutritionFacts? nutrition;
  final ExpiryInfo? expiryInfo;
  final List<ProductClaim> claims;
  final List<String> missingInformation;
  final String? usageGuidance;
  final bool isPopular;
  final String? demoNoticeBatch;
  final int accentHex;

  bool get hasIncompleteData =>
      verificationStatus == DataVerificationStatus.incomplete ||
      missingInformation.isNotEmpty ||
      ocrConfidence < 0.72 ||
      rawIngredientLabels.isEmpty;

  @override
  List<Object?> get props => [
        id,
        name,
        brand,
        category,
        visualShape,
        barcode,
        summary,
        ingredientIds,
        rawIngredientLabels,
        additives,
        dataSource,
        lastUpdated,
        verificationStatus,
        ocrConfidence,
        nutrition,
        expiryInfo,
        claims,
        missingInformation,
        usageGuidance,
        isPopular,
        demoNoticeBatch,
        accentHex,
      ];
}

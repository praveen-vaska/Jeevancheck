import '../../../shared/models/product_models.dart';

enum ScanInputMode {
  barcode('Scan Barcode'),
  labelOcr('Scan Product Label'),
  uploadImage('Upload Image'),
  manualName('Enter Product Name');

  const ScanInputMode(this.label);

  final String label;
}

class ScannerLookupOutcome {
  const ScannerLookupOutcome({
    required this.product,
    required this.extractedIngredients,
    required this.extractedNutritionSummary,
    required this.ocrConfidence,
    required this.requiresUserReview,
    this.detectedExpiry,
    this.scanMethod = 'Barcode',
  });

  final Product product;
  final List<String> extractedIngredients;
  final String extractedNutritionSummary;
  final double ocrConfidence;
  final bool requiresUserReview;
  final DateTime? detectedExpiry;
  final String scanMethod;
}

abstract class ScannerRepository {
  Future<ScannerLookupOutcome> scanByBarcode(String barcode);
  Future<ScannerLookupOutcome> scanByCategorySample(ProductCategory category);
  Future<ScannerLookupOutcome> scanUploadedImage(String? filePath);
  Future<ScannerLookupOutcome> lookupByName(String query);
}

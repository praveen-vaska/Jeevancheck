import '../../../mock_data/mock_products.dart';
import '../../../shared/models/product_models.dart';
import '../domain/scanner_repository.dart';

class MockScannerRepository implements ScannerRepository {
  MockScannerRepository({
    this.simulatedDelay = Duration.zero,
  });

  final Duration simulatedDelay;

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<ScannerLookupOutcome> scanByBarcode(String barcode) async {
    await _delay();
    final product =
        MockProducts.findByBarcode(barcode) ?? MockProducts.all.first;
    return _buildOutcome(product, method: 'Barcode ($barcode)');
  }

  @override
  Future<ScannerLookupOutcome> scanByCategorySample(
    ProductCategory category,
  ) async {
    await _delay();
    final product = MockProducts.all.firstWhere(
      (p) => p.category == category,
      orElse: () => MockProducts.all.first,
    );
    return _buildOutcome(product, method: 'Camera Label OCR');
  }

  @override
  Future<ScannerLookupOutcome> scanUploadedImage(String? filePath) async {
    await _delay();
    // Demonstrate low-confidence OCR confirmation workflow on simulated upload.
    final product = MockProducts.findById('prod_trail_07') ??
        MockProducts.all.last;
    return _buildOutcome(
      product,
      method: filePath != null && filePath.isNotEmpty
          ? 'Uploaded Label Image'
          : 'Sample Label Upload',
    );
  }

  @override
  Future<ScannerLookupOutcome> lookupByName(String query) async {
    await _delay();
    final q = query.trim().toLowerCase();
    final match = MockProducts.all.firstWhere(
      (p) =>
          p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.barcode == q,
      orElse: () => MockProducts.all[2], // QuickBite Noodles fallback demo
    );
    return _buildOutcome(match, method: 'Manual Search');
  }

  ScannerLookupOutcome _buildOutcome(
    Product product, {
    required String method,
  }) {
    final n = product.nutrition;
    final nutritionText = n == null
        ? 'No nutrition panel applicable / detected'
        : 'Serving: ${n.servingSizeText ?? 'N/A'} • Sugar: ${n.sugarPerServingG ?? 'N/A'}g • Sodium: ${n.sodiumPerServingMg ?? 'N/A'}mg';

    return ScannerLookupOutcome(
      product: product,
      extractedIngredients: product.rawIngredientLabels,
      extractedNutritionSummary: nutritionText,
      ocrConfidence: product.ocrConfidence,
      requiresUserReview: product.ocrConfidence < 0.75 || product.hasIncompleteData,
      detectedExpiry: product.expiryInfo?.expiryDate,
      scanMethod: method,
    );
  }
}

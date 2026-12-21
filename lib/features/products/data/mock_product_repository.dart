import 'dart:convert';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../mock_data/mock_ingredients.dart';
import '../../../mock_data/mock_products.dart';
import '../../../shared/models/product_models.dart';
import '../domain/product_repository.dart';

class MockProductRepository implements ProductRepository {
  MockProductRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<List<Product>> getAllProducts() async {
    return MockProducts.all;
  }

  @override
  Future<Product?> getProductById(String id) async {
    return MockProducts.findById(id);
  }

  @override
  Future<Product?> getProductByBarcode(String barcode) async {
    return MockProducts.findByBarcode(barcode);
  }

  @override
  Future<List<IngredientInfo>> getIngredientsForProduct(Product product) async {
    return MockIngredients.resolve(product.ingredientIds);
  }

  @override
  Future<Set<String>> getSavedProductIds() async {
    final stored =
        await _storage.getStringList(AppConstants.keySavedProductIds);
    if (stored == null) {
      return {'prod_ors_08', 'prod_moist_17', 'prod_juice_04'};
    }
    return stored.toSet();
  }

  @override
  Future<Set<String>> toggleSavedProduct(String productId) async {
    final current = await getSavedProductIds();
    if (current.contains(productId)) {
      current.remove(productId);
    } else {
      current.add(productId);
    }
    await _storage.setStringList(
      AppConstants.keySavedProductIds,
      current.toList(),
    );
    return current;
  }

  @override
  Future<void> reportIncorrectInfo({
    required String productId,
    required String note,
  }) async {
    final raw = await _storage.getString(AppConstants.keyReportedProductsJson);
    final list = raw != null
        ? (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
    list.add({
      'productId': productId,
      'note': note,
      'reportedAt': DateTime.now().toIso8601String(),
    });
    await _storage.setString(
      AppConstants.keyReportedProductsJson,
      jsonEncode(list),
    );
  }
}

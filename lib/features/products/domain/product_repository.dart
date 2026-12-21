import '../../../shared/models/product_models.dart';

enum ProductSortOption {
  popular('Popular first'),
  nameAsc('Name (A–Z)'),
  lowestSugar('Lowest sugar'),
  recentlyUpdated('Recently updated');

  const ProductSortOption(this.label);

  final String label;
}

abstract class ProductRepository {
  Future<List<Product>> getAllProducts();
  Future<Product?> getProductById(String id);
  Future<Product?> getProductByBarcode(String barcode);
  Future<List<IngredientInfo>> getIngredientsForProduct(Product product);
  Future<Set<String>> getSavedProductIds();
  Future<Set<String>> toggleSavedProduct(String productId);
  Future<void> reportIncorrectInfo({
    required String productId,
    required String note,
  });
}

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/products/domain/product_repository.dart';
import 'package:jeevancheck/mock_data/mock_ingredients.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

sealed class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class ProductsLoaded extends ProductEvent {
  const ProductsLoaded();
}

class ProductSearchChanged extends ProductEvent {
  const ProductSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class ProductCategorySelected extends ProductEvent {
  const ProductCategorySelected(this.category);
  final ProductCategory? category;
  @override
  List<Object?> get props => [category];
}

class ProductSortChanged extends ProductEvent {
  const ProductSortChanged(this.sort);
  final ProductSortOption sort;
  @override
  List<Object?> get props => [sort];
}

class ProductSaveToggled extends ProductEvent {
  const ProductSaveToggled(this.productId);
  final String productId;
  @override
  List<Object?> get props => [productId];
}

class ProductIncorrectInfoReported extends ProductEvent {
  const ProductIncorrectInfoReported({
    required this.productId,
    required this.note,
  });
  final String productId;
  final String note;
  @override
  List<Object?> get props => [productId, note];
}

class ProductState extends Equatable {
  const ProductState({
    this.isLoading = false,
    this.allProducts = const [],
    this.filteredProducts = const [],
    this.savedIds = const {},
    this.searchQuery = '',
    this.selectedCategory,
    this.sortOption = ProductSortOption.popular,
    this.actionMessage,
    this.errorMessage,
  });

  final bool isLoading;
  final List<Product> allProducts;
  final List<Product> filteredProducts;
  final Set<String> savedIds;
  final String searchQuery;
  final ProductCategory? selectedCategory;
  final ProductSortOption sortOption;
  final String? actionMessage;
  final String? errorMessage;

  List<Product> get popularProducts =>
      allProducts.where((p) => p.isPopular).toList();

  List<Product> get savedProducts =>
      allProducts.where((p) => savedIds.contains(p.id)).toList();

  ProductState copyWith({
    bool? isLoading,
    List<Product>? allProducts,
    List<Product>? filteredProducts,
    Set<String>? savedIds,
    String? searchQuery,
    ProductCategory? selectedCategory,
    bool clearCategory = false,
    ProductSortOption? sortOption,
    String? actionMessage,
    bool clearMessage = false,
    String? errorMessage,
  }) {
    return ProductState(
      isLoading: isLoading ?? this.isLoading,
      allProducts: allProducts ?? this.allProducts,
      filteredProducts: filteredProducts ?? this.filteredProducts,
      savedIds: savedIds ?? this.savedIds,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory:
          clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      sortOption: sortOption ?? this.sortOption,
      actionMessage:
          clearMessage ? null : (actionMessage ?? this.actionMessage),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        allProducts,
        filteredProducts,
        savedIds,
        searchQuery,
        selectedCategory,
        sortOption,
        actionMessage,
        errorMessage,
      ];
}

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._repository) : super(const ProductState()) {
    on<ProductsLoaded>(_onLoad);
    on<ProductSearchChanged>(_onSearch);
    on<ProductCategorySelected>(_onCategory);
    on<ProductSortChanged>(_onSort);
    on<ProductSaveToggled>(_onToggleSave);
    on<ProductIncorrectInfoReported>(_onReport);
  }

  final ProductRepository _repository;

  Future<void> _onLoad(
    ProductsLoaded event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    try {
      final items = await _repository.getAllProducts();
      final saved = await _repository.getSavedProductIds();
      final next = state.copyWith(
        isLoading: false,
        allProducts: items,
        savedIds: saved,
      );
      emit(next.copyWith(filteredProducts: _applyFilters(next)));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onSearch(ProductSearchChanged event, Emitter<ProductState> emit) {
    final next = state.copyWith(searchQuery: event.query, clearMessage: true);
    emit(next.copyWith(filteredProducts: _applyFilters(next)));
  }

  void _onCategory(ProductCategorySelected event, Emitter<ProductState> emit) {
    final next = event.category == null
        ? state.copyWith(clearCategory: true, clearMessage: true)
        : state.copyWith(selectedCategory: event.category, clearMessage: true);
    emit(next.copyWith(filteredProducts: _applyFilters(next)));
  }

  void _onSort(ProductSortChanged event, Emitter<ProductState> emit) {
    final next = state.copyWith(sortOption: event.sort, clearMessage: true);
    emit(next.copyWith(filteredProducts: _applyFilters(next)));
  }

  Future<void> _onToggleSave(
    ProductSaveToggled event,
    Emitter<ProductState> emit,
  ) async {
    final updated = await _repository.toggleSavedProduct(event.productId);
    final isNowSaved = updated.contains(event.productId);
    emit(state.copyWith(
      savedIds: updated,
      actionMessage: isNowSaved
          ? 'Saved product to your list.'
          : 'Removed product from saved items.',
    ));
  }

  Future<void> _onReport(
    ProductIncorrectInfoReported event,
    Emitter<ProductState> emit,
  ) async {
    await _repository.reportIncorrectInfo(
      productId: event.productId,
      note: event.note,
    );
    emit(state.copyWith(
      actionMessage:
          'Feedback recorded locally in demo mode. Thank you for helping verify labels.',
    ));
  }

  List<Product> _applyFilters(ProductState source) {
    final q = source.searchQuery.trim().toLowerCase();
    final filtered = source.allProducts.where((product) {
      if (source.selectedCategory != null &&
          product.category != source.selectedCategory) {
        return false;
      }
      if (q.isEmpty) return true;
      final ingNames = MockIngredients.resolve(product.ingredientIds)
          .map((i) => i.name.toLowerCase())
          .join(' ');
      return product.name.toLowerCase().contains(q) ||
          product.brand.toLowerCase().contains(q) ||
          product.category.label.toLowerCase().contains(q) ||
          product.barcode.contains(q) ||
          product.rawIngredientLabels.any((l) => l.toLowerCase().contains(q)) ||
          ingNames.contains(q);
    }).toList();

    switch (source.sortOption) {
      case ProductSortOption.popular:
        filtered.sort((a, b) {
          if (a.isPopular == b.isPopular) return a.name.compareTo(b.name);
          return a.isPopular ? -1 : 1;
        });
      case ProductSortOption.nameAsc:
        filtered.sort((a, b) => a.name.compareTo(b.name));
      case ProductSortOption.lowestSugar:
        filtered.sort((a, b) {
          final sa = a.nutrition?.sugarPer100G ?? a.nutrition?.sugarPerServingG ?? 999;
          final sb = b.nutrition?.sugarPer100G ?? b.nutrition?.sugarPerServingG ?? 999;
          return sa.compareTo(sb);
        });
      case ProductSortOption.recentlyUpdated:
        filtered.sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
    }
    return filtered;
  }
}

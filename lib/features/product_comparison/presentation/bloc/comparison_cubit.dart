import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/analysis/domain/product_risk_engine.dart';
import 'package:jeevancheck/mock_data/mock_ingredients.dart';
import 'package:jeevancheck/mock_data/mock_products.dart';
import 'package:jeevancheck/shared/models/analysis_models.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

class ComparisonEntry extends Equatable {
  const ComparisonEntry({
    required this.product,
    required this.analysis,
  });

  final Product product;
  final ProductAnalysisResult analysis;

  @override
  List<Object?> get props => [product, analysis];
}

class ComparisonState extends Equatable {
  const ComparisonState({
    this.selectedIds = const ['prod_choc_01', 'prod_bisc_02'],
    this.entries = const [],
  });

  final List<String> selectedIds;
  final List<ComparisonEntry> entries;

  @override
  List<Object?> get props => [selectedIds, entries];
}

class ComparisonCubit extends Cubit<ComparisonState> {
  ComparisonCubit({
    this.riskEngine = const ProductRiskEngine(),
  }) : super(const ComparisonState());

  final ProductRiskEngine riskEngine;

  void buildComparison(HealthProfile profile) {
    final entries = <ComparisonEntry>[];
    for (final id in state.selectedIds) {
      final product = MockProducts.findById(id);
      if (product == null) continue;
      final analysis = riskEngine.analyze(
        product: product,
        resolvedIngredients: MockIngredients.resolve(product.ingredientIds),
        profile: profile,
      );
      entries.add(ComparisonEntry(product: product, analysis: analysis));
    }
    emit(ComparisonState(selectedIds: state.selectedIds, entries: entries));
  }

  void setProducts(List<String> productIds, HealthProfile profile) {
    final unique = productIds.toSet().take(3).toList();
    emit(ComparisonState(selectedIds: unique, entries: state.entries));
    buildComparison(profile);
  }

  void addProduct(String productId, HealthProfile profile) {
    if (state.selectedIds.contains(productId)) return;
    final updated = [...state.selectedIds];
    if (updated.length >= 3) {
      updated.removeLast();
    }
    updated.add(productId);
    setProducts(updated, profile);
  }

  void removeProduct(String productId, HealthProfile profile) {
    if (state.selectedIds.length <= 1) return;
    final updated =
        state.selectedIds.where((id) => id != productId).toList();
    setProducts(updated, profile);
  }
}

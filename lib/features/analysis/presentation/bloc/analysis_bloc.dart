import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/analysis/domain/analysis_repository.dart';
import 'package:jeevancheck/features/products/domain/product_repository.dart';
import 'package:jeevancheck/shared/models/analysis_models.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';
import 'package:jeevancheck/shared/models/product_models.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

sealed class AnalysisEvent extends Equatable {
  const AnalysisEvent();
  @override
  List<Object?> get props => [];
}

class AnalysisRequested extends AnalysisEvent {
  const AnalysisRequested({
    required this.productId,
    required this.profile,
    this.activeAlerts = const [],
  });

  final String productId;
  final HealthProfile profile;
  final List<SafetyAlertItem> activeAlerts;

  @override
  List<Object?> get props => [productId, profile, activeAlerts];
}

class AnalysisCustomProductRequested extends AnalysisEvent {
  const AnalysisCustomProductRequested({
    required this.product,
    required this.profile,
    this.activeAlerts = const [],
  });

  final Product product;
  final HealthProfile profile;
  final List<SafetyAlertItem> activeAlerts;

  @override
  List<Object?> get props => [product, profile, activeAlerts];
}

class AnalysisAskAiSubmitted extends AnalysisEvent {
  const AnalysisAskAiSubmitted({
    required this.question,
    required this.profile,
  });

  final String question;
  final HealthProfile profile;

  @override
  List<Object?> get props => [question, profile];
}

class AnalysisState extends Equatable {
  const AnalysisState({
    this.isLoading = false,
    this.isAskingAi = false,
    this.product,
    this.ingredients = const [],
    this.result,
    this.aiAnswer,
    this.lastQuestion,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isAskingAi;
  final Product? product;
  final List<IngredientInfo> ingredients;
  final ProductAnalysisResult? result;
  final String? aiAnswer;
  final String? lastQuestion;
  final String? errorMessage;

  AnalysisState copyWith({
    bool? isLoading,
    bool? isAskingAi,
    Product? product,
    List<IngredientInfo>? ingredients,
    ProductAnalysisResult? result,
    String? aiAnswer,
    bool clearAi = false,
    String? lastQuestion,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AnalysisState(
      isLoading: isLoading ?? this.isLoading,
      isAskingAi: isAskingAi ?? this.isAskingAi,
      product: product ?? this.product,
      ingredients: ingredients ?? this.ingredients,
      result: result ?? this.result,
      aiAnswer: clearAi ? null : (aiAnswer ?? this.aiAnswer),
      lastQuestion: clearAi ? null : (lastQuestion ?? this.lastQuestion),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isAskingAi,
        product,
        ingredients,
        result,
        aiAnswer,
        lastQuestion,
        errorMessage,
      ];
}

class AnalysisBloc extends Bloc<AnalysisEvent, AnalysisState> {
  AnalysisBloc({
    required this._productRepository,
    required this._analysisRepository,
  })  : super(const AnalysisState()) {
    on<AnalysisRequested>(_onAnalyzeById);
    on<AnalysisCustomProductRequested>(_onAnalyzeCustom);
    on<AnalysisAskAiSubmitted>(_onAskAi);
  }

  final ProductRepository _productRepository;
  final AnalysisRepository _analysisRepository;

  List<IngredientInfo> _mergeIngredients(
    List<IngredientInfo> catalog,
    List<IngredientInfo> aiIngredients,
  ) {
    if (aiIngredients.isEmpty) return catalog;
    final seenNames = catalog.map((e) => e.name.toLowerCase()).toSet();
    final merged = List<IngredientInfo>.from(catalog);
    for (final ai in aiIngredients) {
      if (!seenNames.contains(ai.name.toLowerCase())) {
        merged.add(ai);
        seenNames.add(ai.name.toLowerCase());
      }
    }
    return merged;
  }

  Future<void> _onAnalyzeById(
    AnalysisRequested event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearAi: true));
    try {
      final product = await _productRepository.getProductById(event.productId);
      if (product == null) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: 'Product not found in demo catalog.',
        ));
        return;
      }
      final ingredients =
          await _analysisRepository.resolveIngredients(product);
      final result = await _analysisRepository.analyzeProduct(
        product: product,
        profile: event.profile,
        activeAlerts: event.activeAlerts,
      );
      emit(state.copyWith(
        isLoading: false,
        product: product,
        ingredients: _mergeIngredients(ingredients, result.aiIngredients),
        result: result,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onAnalyzeCustom(
    AnalysisCustomProductRequested event,
    Emitter<AnalysisState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearAi: true));
    try {
      final ingredients =
          await _analysisRepository.resolveIngredients(event.product);
      final result = await _analysisRepository.analyzeProduct(
        product: event.product,
        profile: event.profile,
        activeAlerts: event.activeAlerts,
      );
      emit(state.copyWith(
        isLoading: false,
        product: event.product,
        ingredients: _mergeIngredients(ingredients, result.aiIngredients),
        result: result,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onAskAi(
    AnalysisAskAiSubmitted event,
    Emitter<AnalysisState> emit,
  ) async {
    final product = state.product;
    final result = state.result;
    if (product == null || result == null || event.question.trim().isEmpty) {
      return;
    }
    emit(state.copyWith(isAskingAi: true, lastQuestion: event.question.trim()));
    final answer = await _analysisRepository.askAiAboutProduct(
      product: product,
      analysis: result,
      profile: event.profile,
      question: event.question.trim(),
    );
    emit(state.copyWith(isAskingAi: false, aiAnswer: answer));
  }
}

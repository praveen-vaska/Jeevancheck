import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/history/domain/history_repository.dart';
import 'package:jeevancheck/features/notifications/domain/notification_repository.dart';
import 'package:jeevancheck/features/products/domain/product_repository.dart';
import 'package:jeevancheck/mock_data/mock_ingredients.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';
import 'package:jeevancheck/shared/models/product_models.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class HomeDashboardLoaded extends HomeEvent {
  const HomeDashboardLoaded({this.profile});
  final HealthProfile? profile;
  @override
  List<Object?> get props => [profile];
}

class HomeSearchQueryUpdated extends HomeEvent {
  const HomeSearchQueryUpdated(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class HomeState extends Equatable {
  const HomeState({
    this.isLoading = false,
    this.recentScans = const [],
    this.featuredProducts = const [],
    this.searchResults = const [],
    this.safetyAlerts = const [],
    this.searchQuery = '',
    this.totalCatalogCount = 0,
    this.errorMessage,
  });

  final bool isLoading;
  final List<ScanHistoryEntry> recentScans;
  final List<Product> featuredProducts;
  final List<Product> searchResults;
  final List<SafetyAlertItem> safetyAlerts;
  final String searchQuery;
  final int totalCatalogCount;
  final String? errorMessage;

  HomeState copyWith({
    bool? isLoading,
    List<ScanHistoryEntry>? recentScans,
    List<Product>? featuredProducts,
    List<Product>? searchResults,
    List<SafetyAlertItem>? safetyAlerts,
    String? searchQuery,
    int? totalCatalogCount,
    String? errorMessage,
  }) {
    return HomeState(
      isLoading: isLoading ?? this.isLoading,
      recentScans: recentScans ?? this.recentScans,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      searchResults: searchResults ?? this.searchResults,
      safetyAlerts: safetyAlerts ?? this.safetyAlerts,
      searchQuery: searchQuery ?? this.searchQuery,
      totalCatalogCount: totalCatalogCount ?? this.totalCatalogCount,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        recentScans,
        featuredProducts,
        searchResults,
        safetyAlerts,
        searchQuery,
        totalCatalogCount,
        errorMessage,
      ];
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required this._productRepository,
    required this._historyRepository,
    required this._notificationRepository,
  })  : super(const HomeState()) {
    on<HomeDashboardLoaded>(_onLoad);
    on<HomeSearchQueryUpdated>(_onSearch);
  }

  final ProductRepository _productRepository;
  final HistoryRepository _historyRepository;
  final NotificationRepository _notificationRepository;
  List<Product> _catalogCache = const [];

  Future<void> _onLoad(
    HomeDashboardLoaded event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      _catalogCache = await _productRepository.getAllProducts();
      final history = await _historyRepository.loadHistory();
      final alerts = await _notificationRepository.loadAlerts();
      emit(state.copyWith(
        isLoading: false,
        recentScans: history.take(4).toList(),
        featuredProducts: _catalogCache.where((p) => p.isPopular).take(4).toList(),
        safetyAlerts: alerts.where((a) => a.isOfficialNotice).toList(),
        totalCatalogCount: _catalogCache.length,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onSearch(
    HomeSearchQueryUpdated event,
    Emitter<HomeState> emit,
  ) async {
    final q = event.query.trim().toLowerCase();
    if (_catalogCache.isEmpty) {
      _catalogCache = await _productRepository.getAllProducts();
    }
    if (q.isEmpty) {
      emit(state.copyWith(searchQuery: '', searchResults: const []));
      return;
    }
    final matches = _catalogCache.where((p) {
      final ings = MockIngredients.resolve(p.ingredientIds)
          .map((e) => e.name.toLowerCase())
          .join(' ');
      return p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.label.toLowerCase().contains(q) ||
          p.rawIngredientLabels.any((i) => i.toLowerCase().contains(q)) ||
          ings.contains(q);
    }).toList();
    emit(state.copyWith(searchQuery: event.query, searchResults: matches));
  }
}

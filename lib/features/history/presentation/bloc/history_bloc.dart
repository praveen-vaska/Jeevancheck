import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/history/domain/history_repository.dart';
import 'package:jeevancheck/shared/models/analysis_models.dart';
import 'package:jeevancheck/shared/models/product_models.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

enum HistorySortOrder {
  newestFirst('Newest first'),
  oldestFirst('Oldest first');

  const HistorySortOrder(this.label);
  final String label;
}

sealed class HistoryEvent extends Equatable {
  const HistoryEvent();
  @override
  List<Object?> get props => [];
}

class HistoryLoaded extends HistoryEvent {
  const HistoryLoaded();
}

class HistoryEntryRecorded extends HistoryEvent {
  const HistoryEntryRecorded(this.entry);
  final ScanHistoryEntry entry;
  @override
  List<Object?> get props => [entry];
}

class HistoryEntryDeleted extends HistoryEvent {
  const HistoryEntryDeleted(this.entryId);
  final String entryId;
  @override
  List<Object?> get props => [entryId];
}

class HistoryAllCleared extends HistoryEvent {
  const HistoryAllCleared();
}

class HistorySearchChanged extends HistoryEvent {
  const HistorySearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class HistoryCategoryFilterChanged extends HistoryEvent {
  const HistoryCategoryFilterChanged(this.category);
  final ProductCategory? category;
  @override
  List<Object?> get props => [category];
}

class HistoryDateFilterChanged extends HistoryEvent {
  const HistoryDateFilterChanged(this.filter);
  final HistoryDateFilter filter;
  @override
  List<Object?> get props => [filter];
}

class HistoryAssessmentFilterChanged extends HistoryEvent {
  const HistoryAssessmentFilterChanged(this.level);
  final SafetyLevel? level;
  @override
  List<Object?> get props => [level];
}

class HistorySortOrderChanged extends HistoryEvent {
  const HistorySortOrderChanged(this.sortOrder);
  final HistorySortOrder sortOrder;
  @override
  List<Object?> get props => [sortOrder];
}

class HistoryLoadMoreRequested extends HistoryEvent {
  const HistoryLoadMoreRequested();
}

class HistoryState extends Equatable {
  const HistoryState({
    this.isLoading = false,
    this.entries = const [],
    this.searchQuery = '',
    this.categoryFilter,
    this.dateFilter = HistoryDateFilter.all,
    this.assessmentFilter,
    this.sortOrder = HistorySortOrder.newestFirst,
    this.pageLimit = 20,
    this.errorMessage,
  });

  final bool isLoading;
  final List<ScanHistoryEntry> entries;
  final String searchQuery;
  final ProductCategory? categoryFilter;
  final HistoryDateFilter dateFilter;
  final SafetyLevel? assessmentFilter;
  final HistorySortOrder sortOrder;
  final int pageLimit;
  final String? errorMessage;

  List<ScanHistoryEntry> get filteredEntries {
    final now = DateTime.now();
    final q = searchQuery.trim().toLowerCase();
    final list = entries.where((e) {
      if (categoryFilter != null && e.category != categoryFilter) return false;
      if (assessmentFilter != null && e.generalLevel != assessmentFilter) {
        return false;
      }
      switch (dateFilter) {
        case HistoryDateFilter.all:
          break;
        case HistoryDateFilter.today:
          if (now.difference(e.scannedAt).inHours > 24) return false;
        case HistoryDateFilter.week:
          if (now.difference(e.scannedAt).inDays > 7) return false;
        case HistoryDateFilter.month:
          if (now.difference(e.scannedAt).inDays > 30) return false;
      }
      if (q.isEmpty) return true;
      return e.productName.toLowerCase().contains(q) ||
          e.brand.toLowerCase().contains(q) ||
          e.category.label.toLowerCase().contains(q);
    }).toList();

    list.sort(
      (a, b) => sortOrder == HistorySortOrder.newestFirst
          ? b.scannedAt.compareTo(a.scannedAt)
          : a.scannedAt.compareTo(b.scannedAt),
    );
    return list;
  }

  List<ScanHistoryEntry> get pagedEntries =>
      filteredEntries.take(pageLimit).toList();

  bool get hasMore => filteredEntries.length > pageLimit;

  HistoryState copyWith({
    bool? isLoading,
    List<ScanHistoryEntry>? entries,
    String? searchQuery,
    ProductCategory? categoryFilter,
    bool clearCategory = false,
    HistoryDateFilter? dateFilter,
    SafetyLevel? assessmentFilter,
    bool clearAssessment = false,
    HistorySortOrder? sortOrder,
    int? pageLimit,
    String? errorMessage,
  }) {
    return HistoryState(
      isLoading: isLoading ?? this.isLoading,
      entries: entries ?? this.entries,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter:
          clearCategory ? null : (categoryFilter ?? this.categoryFilter),
      dateFilter: dateFilter ?? this.dateFilter,
      assessmentFilter:
          clearAssessment ? null : (assessmentFilter ?? this.assessmentFilter),
      sortOrder: sortOrder ?? this.sortOrder,
      pageLimit: pageLimit ?? this.pageLimit,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        entries,
        searchQuery,
        categoryFilter,
        dateFilter,
        assessmentFilter,
        sortOrder,
        pageLimit,
        errorMessage,
      ];
}

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc(this._repository) : super(const HistoryState()) {
    on<HistoryLoaded>(_onLoad);
    on<HistoryEntryRecorded>(_onRecord);
    on<HistoryEntryDeleted>(_onDelete);
    on<HistoryAllCleared>(_onClear);
    on<HistorySearchChanged>(_onSearch);
    on<HistoryCategoryFilterChanged>(_onCategory);
    on<HistoryDateFilterChanged>(_onDate);
    on<HistoryAssessmentFilterChanged>(_onAssessment);
    on<HistorySortOrderChanged>(_onSort);
    on<HistoryLoadMoreRequested>(_onLoadMore);
  }

  final HistoryRepository _repository;

  Future<void> _onLoad(HistoryLoaded event, Emitter<HistoryState> emit) async {
    emit(state.copyWith(isLoading: true));
    try {
      final list = await _repository.loadHistory();
      emit(state.copyWith(isLoading: false, entries: list));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onRecord(
    HistoryEntryRecorded event,
    Emitter<HistoryState> emit,
  ) async {
    final updated = await _repository.addEntry(event.entry);
    emit(state.copyWith(entries: updated));
  }

  Future<void> _onDelete(
    HistoryEntryDeleted event,
    Emitter<HistoryState> emit,
  ) async {
    final updated = await _repository.removeEntry(event.entryId);
    emit(state.copyWith(entries: updated));
  }

  Future<void> _onClear(
    HistoryAllCleared event,
    Emitter<HistoryState> emit,
  ) async {
    final updated = await _repository.clearAll();
    emit(state.copyWith(entries: updated));
  }

  void _onSearch(HistorySearchChanged event, Emitter<HistoryState> emit) {
    emit(state.copyWith(searchQuery: event.query));
  }

  void _onCategory(
    HistoryCategoryFilterChanged event,
    Emitter<HistoryState> emit,
  ) {
    emit(
      event.category == null
          ? state.copyWith(clearCategory: true)
          : state.copyWith(categoryFilter: event.category),
    );
  }

  void _onDate(
    HistoryDateFilterChanged event,
    Emitter<HistoryState> emit,
  ) {
    emit(state.copyWith(dateFilter: event.filter));
  }

  void _onAssessment(
    HistoryAssessmentFilterChanged event,
    Emitter<HistoryState> emit,
  ) {
    emit(
      event.level == null
          ? state.copyWith(clearAssessment: true)
          : state.copyWith(assessmentFilter: event.level),
    );
  }

  void _onSort(HistorySortOrderChanged event, Emitter<HistoryState> emit) {
    emit(state.copyWith(sortOrder: event.sortOrder));
  }

  void _onLoadMore(
    HistoryLoadMoreRequested event,
    Emitter<HistoryState> emit,
  ) {
    emit(state.copyWith(pageLimit: state.pageLimit + 20));
  }
}

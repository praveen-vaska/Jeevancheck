import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/notifications/domain/notification_repository.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';

sealed class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsLoaded extends NotificationEvent {
  const NotificationsLoaded();
}

class NotificationFilterChanged extends NotificationEvent {
  const NotificationFilterChanged(this.filter);
  final SafetyAlertType? filter;
  @override
  List<Object?> get props => [filter];
}

class NotificationMarkedRead extends NotificationEvent {
  const NotificationMarkedRead(this.alertId);
  final String alertId;
  @override
  List<Object?> get props => [alertId];
}

class NotificationsAllMarkedRead extends NotificationEvent {
  const NotificationsAllMarkedRead();
}

class NotificationState extends Equatable {
  const NotificationState({
    this.isLoading = false,
    this.alerts = const [],
    this.selectedFilter,
    this.errorMessage,
  });

  final bool isLoading;
  final List<SafetyAlertItem> alerts;
  final SafetyAlertType? selectedFilter;
  final String? errorMessage;

  int get unreadCount => alerts.where((a) => !a.isRead).length;

  List<SafetyAlertItem> get filteredAlerts {
    if (selectedFilter == null) return alerts;
    return alerts.where((a) => a.type == selectedFilter).toList();
  }

  NotificationState copyWith({
    bool? isLoading,
    List<SafetyAlertItem>? alerts,
    SafetyAlertType? selectedFilter,
    bool clearFilter = false,
    String? errorMessage,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      alerts: alerts ?? this.alerts,
      selectedFilter:
          clearFilter ? null : (selectedFilter ?? this.selectedFilter),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [isLoading, alerts, selectedFilter, errorMessage];
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc(this._repository) : super(const NotificationState()) {
    on<NotificationsLoaded>(_onLoad);
    on<NotificationFilterChanged>(_onFilter);
    on<NotificationMarkedRead>(_onMarkRead);
    on<NotificationsAllMarkedRead>(_onMarkAll);
  }

  final NotificationRepository _repository;

  Future<void> _onLoad(
    NotificationsLoaded event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));
    try {
      final alerts = await _repository.loadAlerts();
      emit(state.copyWith(isLoading: false, alerts: alerts));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  void _onFilter(
    NotificationFilterChanged event,
    Emitter<NotificationState> emit,
  ) {
    emit(
      event.filter == null
          ? state.copyWith(clearFilter: true)
          : state.copyWith(selectedFilter: event.filter),
    );
  }

  Future<void> _onMarkRead(
    NotificationMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    final updated = await _repository.markRead(event.alertId);
    emit(state.copyWith(alerts: updated));
  }

  Future<void> _onMarkAll(
    NotificationsAllMarkedRead event,
    Emitter<NotificationState> emit,
  ) async {
    final updated = await _repository.markAllRead();
    emit(state.copyWith(alerts: updated));
  }
}

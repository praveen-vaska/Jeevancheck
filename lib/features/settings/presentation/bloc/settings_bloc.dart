import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/settings_repository.dart';

sealed class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class SettingsLoaded extends SettingsEvent {
  const SettingsLoaded();
}

class SettingsUpdated extends SettingsEvent {
  const SettingsUpdated(this.settings);
  final AppSettings settings;
  @override
  List<Object?> get props => [settings];
}

class SettingsDemoDataCleared extends SettingsEvent {
  const SettingsDemoDataCleared();
}

class SettingsState extends Equatable {
  const SettingsState({
    this.isLoading = false,
    this.settings = const AppSettings(),
    this.statusMessage,
  });

  final bool isLoading;
  final AppSettings settings;
  final String? statusMessage;

  SettingsState copyWith({
    bool? isLoading,
    AppSettings? settings,
    String? statusMessage,
    bool clearMessage = false,
  }) {
    return SettingsState(
      isLoading: isLoading ?? this.isLoading,
      settings: settings ?? this.settings,
      statusMessage: clearMessage ? null : (statusMessage ?? this.statusMessage),
    );
  }

  @override
  List<Object?> get props => [isLoading, settings, statusMessage];
}

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repository) : super(const SettingsState()) {
    on<SettingsLoaded>(_onLoad);
    on<SettingsUpdated>(_onUpdate);
    on<SettingsDemoDataCleared>(_onClearData);
  }

  final SettingsRepository _repository;

  Future<void> _onLoad(
    SettingsLoaded event,
    Emitter<SettingsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessage: true));
    final loaded = await _repository.loadSettings();
    emit(state.copyWith(isLoading: false, settings: loaded));
  }

  Future<void> _onUpdate(
    SettingsUpdated event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.saveSettings(event.settings);
    emit(state.copyWith(
      settings: event.settings,
      statusMessage: 'Preferences updated.',
    ));
  }

  Future<void> _onClearData(
    SettingsDemoDataCleared event,
    Emitter<SettingsState> emit,
  ) async {
    await _repository.clearAllLocalDemoData();
    emit(state.copyWith(
      statusMessage: 'Local demo history, saved items, and drafts cleared.',
    ));
  }
}

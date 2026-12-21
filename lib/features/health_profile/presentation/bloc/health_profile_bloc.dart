import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/health_profile/domain/health_profile_repository.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';

sealed class HealthProfileEvent extends Equatable {
  const HealthProfileEvent();
  @override
  List<Object?> get props => [];
}

class HealthProfileLoaded extends HealthProfileEvent {
  const HealthProfileLoaded();
}

class HealthProfileUpdated extends HealthProfileEvent {
  const HealthProfileUpdated(this.profile);
  final HealthProfile profile;
  @override
  List<Object?> get props => [profile];
}

class HealthProfileAllergyAdded extends HealthProfileEvent {
  const HealthProfileAllergyAdded(this.entry);
  final AllergyEntry entry;
  @override
  List<Object?> get props => [entry];
}

class HealthProfileAllergyRemoved extends HealthProfileEvent {
  const HealthProfileAllergyRemoved(this.name);
  final String name;
  @override
  List<Object?> get props => [name];
}

class HealthProfileIntoleranceToggled extends HealthProfileEvent {
  const HealthProfileIntoleranceToggled(this.intolerance);
  final String intolerance;
  @override
  List<Object?> get props => [intolerance];
}

class HealthProfileResetRequested extends HealthProfileEvent {
  const HealthProfileResetRequested();
}

class HealthProfileState extends Equatable {
  const HealthProfileState({
    this.isLoading = false,
    this.isSaved = false,
    this.profile = const HealthProfile(),
    this.errorMessage,
  });

  final bool isLoading;
  final bool isSaved;
  final HealthProfile profile;
  final String? errorMessage;

  HealthProfileState copyWith({
    bool? isLoading,
    bool? isSaved,
    HealthProfile? profile,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HealthProfileState(
      isLoading: isLoading ?? this.isLoading,
      isSaved: isSaved ?? false,
      profile: profile ?? this.profile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [isLoading, isSaved, profile, errorMessage];
}

class HealthProfileBloc
    extends Bloc<HealthProfileEvent, HealthProfileState> {
  HealthProfileBloc(this._repository) : super(const HealthProfileState()) {
    on<HealthProfileLoaded>(_onLoad);
    on<HealthProfileUpdated>(_onUpdate);
    on<HealthProfileAllergyAdded>(_onAddAllergy);
    on<HealthProfileAllergyRemoved>(_onRemoveAllergy);
    on<HealthProfileIntoleranceToggled>(_onToggleIntolerance);
    on<HealthProfileResetRequested>(_onReset);
  }

  final HealthProfileRepository _repository;

  Future<void> _onLoad(
    HealthProfileLoaded event,
    Emitter<HealthProfileState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final profile = await _repository.loadProfile();
      emit(state.copyWith(isLoading: false, profile: profile));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }

  Future<void> _onUpdate(
    HealthProfileUpdated event,
    Emitter<HealthProfileState> emit,
  ) async {
    await _repository.saveProfile(event.profile);
    emit(state.copyWith(profile: event.profile, isSaved: true));
  }

  Future<void> _onAddAllergy(
    HealthProfileAllergyAdded event,
    Emitter<HealthProfileState> emit,
  ) async {
    final cleaned = event.entry.name.trim();
    if (cleaned.isEmpty) return;
    final current = List<AllergyEntry>.from(state.profile.allergies);
    final idx = current.indexWhere(
      (a) => a.name.toLowerCase() == cleaned.toLowerCase(),
    );
    if (idx >= 0) {
      current[idx] = event.entry;
    } else {
      current.add(event.entry);
    }
    final updated = state.profile.copyWith(allergies: current);
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, isSaved: true));
  }

  Future<void> _onRemoveAllergy(
    HealthProfileAllergyRemoved event,
    Emitter<HealthProfileState> emit,
  ) async {
    final current = state.profile.allergies
        .where((a) => a.name.toLowerCase() != event.name.toLowerCase())
        .toList();
    final updated = state.profile.copyWith(allergies: current);
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, isSaved: true));
  }

  Future<void> _onToggleIntolerance(
    HealthProfileIntoleranceToggled event,
    Emitter<HealthProfileState> emit,
  ) async {
    final list = List<String>.from(state.profile.intolerances);
    if (list.contains(event.intolerance)) {
      list.remove(event.intolerance);
    } else {
      list.add(event.intolerance);
    }
    final updated = state.profile.copyWith(intolerances: list);
    await _repository.saveProfile(updated);
    emit(state.copyWith(profile: updated, isSaved: true));
  }

  Future<void> _onReset(
    HealthProfileResetRequested event,
    Emitter<HealthProfileState> emit,
  ) async {
    final reset = await _repository.resetProfile();
    emit(state.copyWith(profile: reset, isSaved: true));
  }
}

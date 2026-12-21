import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../data/mock_onboarding_repository.dart';

class OnboardingState extends Equatable {
  const OnboardingState({
    this.currentPage = 0,
    this.isCompleted = false,
    this.isLoaded = false,
  });

  final int currentPage;
  final bool isCompleted;
  final bool isLoaded;

  OnboardingState copyWith({
    int? currentPage,
    bool? isCompleted,
    bool? isLoaded,
  }) {
    return OnboardingState(
      currentPage: currentPage ?? this.currentPage,
      isCompleted: isCompleted ?? this.isCompleted,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }

  @override
  List<Object?> get props => [currentPage, isCompleted, isLoaded];
}

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  Future<void> checkStatus() async {
    final done = await _repository.isOnboardingCompleted();
    emit(state.copyWith(isCompleted: done, isLoaded: true));
  }

  void setPage(int page) {
    emit(state.copyWith(currentPage: page.clamp(0, 3)));
  }

  Future<void> completeOnboarding() async {
    await _repository.markOnboardingCompleted();
    emit(state.copyWith(isCompleted: true, isLoaded: true));
  }

  Future<void> resetOnboarding() async {
    await _repository.resetOnboarding();
    emit(state.copyWith(currentPage: 0, isCompleted: false, isLoaded: true));
  }
}

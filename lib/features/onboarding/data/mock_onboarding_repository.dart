import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';

abstract class OnboardingRepository {
  Future<bool> isOnboardingCompleted();
  Future<void> markOnboardingCompleted();
  Future<void> resetOnboarding();
}

class MockOnboardingRepository implements OnboardingRepository {
  MockOnboardingRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<bool> isOnboardingCompleted() async {
    return (await _storage.getBool(AppConstants.keyOnboardingComplete)) ??
        false;
  }

  @override
  Future<void> markOnboardingCompleted() async {
    await _storage.setBool(AppConstants.keyOnboardingComplete, true);
  }

  @override
  Future<void> resetOnboarding() async {
    await _storage.remove(AppConstants.keyOnboardingComplete);
  }
}

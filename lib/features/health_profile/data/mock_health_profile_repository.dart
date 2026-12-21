import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../mock_data/mock_health_profiles.dart';
import '../../../shared/models/health_profile.dart';
import '../domain/health_profile_repository.dart';

class MockHealthProfileRepository implements HealthProfileRepository {
  MockHealthProfileRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<HealthProfile> loadProfile() async {
    final raw = await _storage.getString(AppConstants.keyHealthProfileJson);
    return HealthProfile.decode(raw) ?? MockHealthProfiles.defaultDemoProfile;
  }

  @override
  Future<void> saveProfile(HealthProfile profile) async {
    await _storage.setString(
      AppConstants.keyHealthProfileJson,
      profile.encode(),
    );
  }

  @override
  Future<HealthProfile> resetProfile() async {
    const empty = HealthProfile(
      dietaryPreference: DietaryPreference.none,
      privacyConsentAccepted: true,
    );
    await saveProfile(empty);
    return empty;
  }
}

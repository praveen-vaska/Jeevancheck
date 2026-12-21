import '../../../shared/models/health_profile.dart';

abstract class HealthProfileRepository {
  Future<HealthProfile> loadProfile();
  Future<void> saveProfile(HealthProfile profile);
  Future<HealthProfile> resetProfile();
}

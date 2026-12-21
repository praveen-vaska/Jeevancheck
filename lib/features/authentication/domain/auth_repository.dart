import '../../../shared/models/user_and_alert_models.dart';

abstract class AuthRepository {
  Future<DemoUser?> getCurrentUser();

  Future<DemoUser> login({
    required String email,
    required String password,
  });

  Future<DemoUser> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  });

  Future<DemoUser> loginWithGoogle();

  Future<void> requestPasswordReset(String email);

  Future<bool> verifyOtp(String otpCode);

  Future<String?> refreshSessionToken();

  Future<DemoUser> continueAsGuest();

  Future<void> deleteAccount();

  Future<void> logout();
}

import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/auth_repository.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<DemoUser?> getCurrentUser() async {
    final raw = await _storage.getString(AppConstants.keyAuthUserJson);
    return DemoUser.decode(raw);
  }

  @override
  Future<DemoUser> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || !email.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.trim().length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }
    final localPart = email.split('@').first.trim();
    final formattedName = localPart.isEmpty
        ? 'JeevanCheck User'
        : localPart[0].toUpperCase() + localPart.substring(1);
    final user = DemoUser(
      id: 'user_${email.hashCode.abs()}',
      name: formattedName,
      email: email.trim(),
      isGuest: false,
    );
    await _storage.setString(AppConstants.keyAuthUserJson, user.encode());
    return user;
  }

  @override
  Future<DemoUser> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    if (name.trim().length < 2) {
      throw const FormatException('Please enter your full name.');
    }
    if (!email.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }
    final user = DemoUser(
      id: 'user_${email.hashCode.abs()}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      isGuest: false,
    );
    await _storage.setString(AppConstants.keyAuthUserJson, user.encode());
    return user;
  }

  @override
  Future<DemoUser> loginWithGoogle() async {
    throw const FormatException(
      'Google Sign-In requires Firebase configuration in .env.',
    );
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    if (!email.contains('@')) {
      throw const FormatException('Enter a valid email address to reset.');
    }
  }

  @override
  Future<bool> verifyOtp(String otpCode) async {
    final cleaned = otpCode.trim();
    return cleaned.length == 6 && int.tryParse(cleaned) != null;
  }

  @override
  Future<String?> refreshSessionToken() async => null;

  @override
  Future<DemoUser> continueAsGuest() async {
    await _storage.setString(
      AppConstants.keyAuthUserJson,
      DemoUser.guest.encode(),
    );
    return DemoUser.guest;
  }

  @override
  Future<void> deleteAccount() async {
    await logout();
  }

  @override
  Future<void> logout() async {
    await _storage.remove(AppConstants.keyAuthUserJson);
  }
}

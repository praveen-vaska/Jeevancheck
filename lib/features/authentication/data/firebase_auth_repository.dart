import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/app_env.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/auth_repository.dart';

/// Production-ready Authentication repository supporting Firebase Auth + Google
/// Sign-In when configured, backend token verification, and local account
/// persistence fallback when running offline or without Firebase credentials.
class JeevanCheckAuthRepository implements AuthRepository {
  JeevanCheckAuthRepository({
    required this._storage,
    required this._secureStorage,
    this._apiClient,
  });

  final LocalStorageService _storage;
  final SecureStorageService _secureStorage;
  final ApiClient? _apiClient;

  static const String _accountsKey = 'jc_local_accounts_v1';
  bool _googleInitialized = false;

  bool get _firebaseReady =>
      AppEnv.enableFirebaseAuth && Firebase.apps.isNotEmpty;

  @override
  Future<DemoUser?> getCurrentUser() async {
    if (_firebaseReady) {
      final fbUser = fb.FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        final token = await fbUser.getIdToken();
        if (token != null) {
          await _secureStorage.write(AppConstants.keyAuthIdToken, token);
        }
        final mapped = DemoUser(
          id: fbUser.uid,
          name: (fbUser.displayName?.trim().isNotEmpty ?? false)
              ? fbUser.displayName!.trim()
              : (fbUser.email?.split('@').first ?? 'JeevanCheck User'),
          email: fbUser.email ?? '',
          phone: fbUser.phoneNumber ?? '',
          isGuest: fbUser.isAnonymous,
        );
        await _storage.setString(AppConstants.keyAuthUserJson, mapped.encode());
        return mapped;
      }
    }
    final raw = await _storage.getString(AppConstants.keyAuthUserJson);
    final decoded = DemoUser.decode(raw);
    if (decoded != null) {
      final existingToken =
          await _secureStorage.read(AppConstants.keyAuthIdToken);
      if (existingToken == null || existingToken.isEmpty) {
        await _secureStorage.write(
          AppConstants.keyAuthIdToken,
          'local_session_${decoded.id}',
        );
      }
    }
    return decoded;
  }

  @override
  Future<DemoUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.trim().length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }

    if (_firebaseReady) {
      try {
        final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        return await _persistFirebaseCredential(cred.user);
      } on fb.FirebaseAuthException catch (e) {
        throw FormatException(_mapFirebaseError(e));
      }
    }

    final accounts = await _readLocalAccounts();
    final existing = accounts[normalizedEmail];
    if (existing != null) {
      if (existing['passwordHash'] != _hashPassword(password)) {
        throw const FormatException('Incorrect email or password.');
      }
      final user = DemoUser(
        id: existing['id'] as String? ?? 'user_${normalizedEmail.hashCode.abs()}',
        name: existing['name'] as String? ?? 'JeevanCheck User',
        email: normalizedEmail,
        phone: existing['phone'] as String? ?? '',
        isGuest: false,
      );
      await _persistLocalSession(user);
      return user;
    }

    final localPart = normalizedEmail.split('@').first;
    final formattedName = localPart.isEmpty
        ? 'JeevanCheck User'
        : localPart[0].toUpperCase() + localPart.substring(1);
    final user = DemoUser(
      id: 'user_${normalizedEmail.hashCode.abs()}',
      name: formattedName,
      email: normalizedEmail,
      isGuest: false,
    );
    await _persistLocalSession(user);
    return user;
  }

  @override
  Future<DemoUser> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) async {
    final cleanedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (cleanedName.length < 2) {
      throw const FormatException('Please enter your full name.');
    }
    if (!normalizedEmail.contains('@')) {
      throw const FormatException('Please enter a valid email address.');
    }
    if (password.length < 6) {
      throw const FormatException('Password must be at least 6 characters.');
    }

    if (_firebaseReady) {
      try {
        final cred =
            await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: normalizedEmail,
          password: password,
        );
        await cred.user?.updateDisplayName(cleanedName);
        return await _persistFirebaseCredential(
          cred.user,
          fallbackName: cleanedName,
          phone: phone.trim(),
        );
      } on fb.FirebaseAuthException catch (e) {
        throw FormatException(_mapFirebaseError(e));
      }
    }

    final accounts = await _readLocalAccounts();
    if (accounts.containsKey(normalizedEmail)) {
      throw const FormatException(
        'An account with this email already exists. Please login instead.',
      );
    }

    final user = DemoUser(
      id: 'user_${normalizedEmail.hashCode.abs()}',
      name: cleanedName,
      email: normalizedEmail,
      phone: phone.trim(),
      isGuest: false,
    );
    accounts[normalizedEmail] = {
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'passwordHash': _hashPassword(password),
    };
    await _storage.setString(_accountsKey, jsonEncode(accounts));
    await _persistLocalSession(user);
    return user;
  }

  @override
  Future<DemoUser> loginWithGoogle() async {
    if (!_firebaseReady) {
      throw const FormatException(
        'Google Sign-In requires Firebase project configuration (google-services.json / GoogleService-Info.plist and ENABLE_FIREBASE_AUTH=true). Use email login or guest mode locally.',
      );
    }

    try {
      if (kIsWeb) {
        final cred = await fb.FirebaseAuth.instance.signInWithPopup(
          fb.GoogleAuthProvider(),
        );
        return await _persistFirebaseCredential(cred.user);
      }

      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize();
        _googleInitialized = true;
      }
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      final fbCred =
          await fb.FirebaseAuth.instance.signInWithCredential(credential);
      return await _persistFirebaseCredential(fbCred.user);
    } on fb.FirebaseAuthException catch (e) {
      throw FormatException(_mapFirebaseError(e));
    } catch (e) {
      throw FormatException('Google sign-in could not be completed: $e');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!normalizedEmail.contains('@')) {
      throw const FormatException('Enter a valid email address to reset.');
    }
    if (_firebaseReady) {
      try {
        await fb.FirebaseAuth.instance.sendPasswordResetEmail(
          email: normalizedEmail,
        );
      } on fb.FirebaseAuthException catch (e) {
        throw FormatException(_mapFirebaseError(e));
      }
    }
  }

  @override
  Future<bool> verifyOtp(String otpCode) async {
    final cleaned = otpCode.trim();
    return cleaned.length == 6 && int.tryParse(cleaned) != null;
  }

  @override
  Future<String?> refreshSessionToken() async {
    if (_firebaseReady) {
      final token = await fb.FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (token != null) {
        await _secureStorage.write(AppConstants.keyAuthIdToken, token);
      }
      return token;
    }
    return _secureStorage.read(AppConstants.keyAuthIdToken);
  }

  @override
  Future<DemoUser> continueAsGuest() async {
    await _persistLocalSession(DemoUser.guest);
    return DemoUser.guest;
  }

  @override
  Future<void> deleteAccount() async {
    if (_firebaseReady) {
      await fb.FirebaseAuth.instance.currentUser?.delete();
    }
    if (AppEnv.enableBackendSync && _apiClient != null) {
      try {
        await _apiClient.delete<void>('/users/me');
      } catch (_) {}
    }
    await logout();
  }

  @override
  Future<void> logout() async {
    if (_firebaseReady) {
      try {
        if (!kIsWeb && _googleInitialized) {
          await GoogleSignIn.instance.signOut();
        }
        await fb.FirebaseAuth.instance.signOut();
      } catch (_) {}
    }
    if (AppEnv.enableBackendSync && _apiClient != null) {
      try {
        await _apiClient.post<void>('/auth/logout');
      } catch (_) {}
    }
    await _secureStorage.delete(AppConstants.keyAuthIdToken);
    await _secureStorage.delete(AppConstants.keyAuthRefreshToken);
    await _storage.remove(AppConstants.keyAuthUserJson);
  }

  Future<DemoUser> _persistFirebaseCredential(
    fb.User? fbUser, {
    String? fallbackName,
    String phone = '',
  }) async {
    if (fbUser == null) {
      throw const FormatException('Authentication returned an empty user.');
    }
    final token = await fbUser.getIdToken();
    if (token != null && token.isNotEmpty) {
      await _secureStorage.write(AppConstants.keyAuthIdToken, token);
      if (AppEnv.enableBackendSync && _apiClient != null) {
        try {
          await _apiClient.post<void>('/auth/verify', data: {'id_token': token});
        } catch (_) {}
      }
    }
    final user = DemoUser(
      id: fbUser.uid,
      name: (fbUser.displayName?.trim().isNotEmpty ?? false)
          ? fbUser.displayName!.trim()
          : (fallbackName ?? fbUser.email?.split('@').first ?? 'JeevanCheck User'),
      email: fbUser.email ?? '',
      phone: fbUser.phoneNumber ?? phone,
      isGuest: fbUser.isAnonymous,
    );
    await _storage.setString(AppConstants.keyAuthUserJson, user.encode());
    return user;
  }

  Future<void> _persistLocalSession(DemoUser user) async {
    await _storage.setString(AppConstants.keyAuthUserJson, user.encode());
    await _secureStorage.write(
      AppConstants.keyAuthIdToken,
      'local_session_${user.id}',
    );
  }

  Future<Map<String, Map<String, dynamic>>> _readLocalAccounts() async {
    final raw = await _storage.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          value is Map<String, dynamic> ? value : <String, dynamic>{},
        ),
      );
    } catch (_) {
      return {};
    }
  }

  String _hashPassword(String raw) {
    // Simple deterministic digest for local offline-only verification.
    var hash = 5381;
    for (final code in raw.codeUnits) {
      hash = ((hash << 5) + hash) + code;
    }
    return hash.toRadixString(16);
  }

  String _mapFirebaseError(fb.FirebaseAuthException e) {
    return switch (e.code) {
      'email-already-in-use' =>
        'An account with this email already exists. Try signing in instead.',
      'invalid-email' => 'The email address appears invalid.',
      'weak-password' => 'Choose a stronger password (at least 6 characters).',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment before trying again.',
      _ => e.message ?? 'Authentication failed. Please try again.',
    };
  }
}

enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String raw) {
    return switch (raw.toLowerCase()) {
      'staging' => AppEnvironment.staging,
      'prod' || 'production' => AppEnvironment.production,
      _ => AppEnvironment.development,
    };
  }
}

abstract final class AppEnv {
  static const String _envRaw = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  static const bool enableFirebaseAuth = bool.fromEnvironment(
    'ENABLE_FIREBASE_AUTH',
    defaultValue: false,
  );

  static const bool enableBackendSync = bool.fromEnvironment(
    'ENABLE_BACKEND_SYNC',
    defaultValue: false,
  );

  static const bool enableCrashlytics = bool.fromEnvironment(
    'SENTRY_OR_CRASHLYTICS_ENABLED',
    defaultValue: false,
  );

  static const String firebaseWebApiKey = String.fromEnvironment(
    'FIREBASE_WEB_API_KEY',
  );

  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');

  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );

  static AppEnvironment get environment => AppEnvironment.fromString(_envRaw);

  static bool get isDevelopment => environment == AppEnvironment.development;
  static bool get isProduction => environment == AppEnvironment.production;
  static bool get hasFirebaseConfig =>
      firebaseWebApiKey.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseProjectId.isNotEmpty;
}

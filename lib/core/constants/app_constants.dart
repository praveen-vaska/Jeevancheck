abstract final class AppConstants {
  static const String appName = 'JeevanCheck';
  static const String tagline = 'Because Every Life Deserves Clarity.';
  static const String appVersion = '1.0.0';
  static const String rulesVersion = 'jc-rules-v2.0';

  static const String medicalDisclaimer =
      'JeevanCheck provides informational, profile-relative insights from product label data and AI explanations. It does not make medical claims, diagnose conditions, or guarantee product safety.';

  static const String medicineDisclaimer =
      'Package text and AI explanations are informational only. Never start, stop, or alter prescribed medicines or dosages based on OCR or AI output—consult a qualified pharmacist or doctor.';

  static const String cosmeticDisclaimer =
      'Ingredient explanations help highlight potential sensitivities, but cannot guarantee that a cosmetic product is safe or non-irritating for your skin.';

  static const String legalDisclaimer =
      'Complaint drafts are AI-assisted templates that require your review and verification before submission. JeevanCheck does not provide legal representation or auto-file complaints.';

  static const String offlineAiNotice =
      'AI analysis requires an active backend connection. Cached history, saved products, and deterministic label checks remain available offline.';

  static const String demoDataNotice =
      'Local mode uses sample product records alongside on-device ML Kit OCR. Connect the FastAPI backend in .env for live AI analysis and PostgreSQL sync.';

  // Local storage keys (v2 ensures existing installs see Onboarding -> Login/Signup cleanly)
  static const String keyOnboardingComplete = 'jc_v2_onboarding_complete';
  static const String keyHealthProfileSetupDone = 'jc_v2_health_setup_done';
  static const String keyThemeMode = 'jc_theme_mode';
  static const String keyLocaleCode = 'jc_v2_locale_code';
  static const String keyAuthUserJson = 'jc_v2_auth_user';
  static const String keyHealthProfileJson = 'jc_health_profile';
  static const String keyHistoryJson = 'jc_scan_history';
  static const String keySavedProductIds = 'jc_saved_product_ids';
  static const String keyCachedProductsJson = 'jc_cached_products';
  static const String keyCachedAnalysesJson = 'jc_cached_analyses';
  static const String keyPendingSyncQueueJson = 'jc_pending_sync_queue';
  static const String keySettingsJson = 'jc_v2_settings';
  static const String keyComplaintsJson = 'jc_saved_complaints';
  static const String keyReadAlertIds = 'jc_read_alert_ids';
  static const String keyReportedProductsJson = 'jc_reported_products';

  // Secure storage keys
  static const String keyAuthIdToken = 'jc_secure_id_token';
  static const String keyAuthRefreshToken = 'jc_secure_refresh_token';
}

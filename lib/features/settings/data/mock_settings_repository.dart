import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../domain/settings_repository.dart';

class MockSettingsRepository implements SettingsRepository {
  MockSettingsRepository(this._storage);

  final LocalStorageService _storage;

  @override
  Future<ThemeMode> loadThemeMode() async {
    final raw = await _storage.getString(AppConstants.keyThemeMode);
    return switch (raw) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    await _storage.setString(AppConstants.keyThemeMode, mode.name);
  }

  @override
  Future<AppSettings> loadSettings() async {
    final raw = await _storage.getString(AppConstants.keySettingsJson);
    return AppSettings.decode(raw) ?? const AppSettings();
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    await _storage.setString(AppConstants.keySettingsJson, settings.encode());
  }

  @override
  Future<void> clearAllLocalDemoData() async {
    await _storage.clearKeys([
      AppConstants.keyHealthProfileJson,
      AppConstants.keyHistoryJson,
      AppConstants.keySavedProductIds,
      AppConstants.keyComplaintsJson,
      AppConstants.keyReadAlertIds,
      AppConstants.keyReportedProductsJson,
    ]);
  }
}

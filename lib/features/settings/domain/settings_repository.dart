import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.preferredLanguage = 'English',
    this.themePalette = 'emerald',
    this.useBackendAi = true,
    this.backendBaseUrl = '',
    this.ttsSpeechRate = 0.34,
    this.pushRecallAlerts = true,
    this.personalizedSafetyTips = true,
    this.saveLocalHistory = true,
    this.analyticsOptIn = false,
    this.reducedMotion = false,
    this.highContrast = false,
    this.largeTextBoost = false,
    this.simplifiedLanguage = true,
  });

  final String preferredLanguage;
  final String themePalette;
  final bool useBackendAi;
  final String backendBaseUrl;
  final double ttsSpeechRate;
  final bool pushRecallAlerts;
  final bool personalizedSafetyTips;
  final bool saveLocalHistory;
  final bool analyticsOptIn;
  final bool reducedMotion;
  final bool highContrast;
  final bool largeTextBoost;
  final bool simplifiedLanguage;

  AppSettings copyWith({
    String? preferredLanguage,
    String? themePalette,
    bool? useBackendAi,
    String? backendBaseUrl,
    double? ttsSpeechRate,
    bool? pushRecallAlerts,
    bool? personalizedSafetyTips,
    bool? saveLocalHistory,
    bool? analyticsOptIn,
    bool? reducedMotion,
    bool? highContrast,
    bool? largeTextBoost,
    bool? simplifiedLanguage,
  }) {
    return AppSettings(
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      themePalette: themePalette ?? this.themePalette,
      useBackendAi: useBackendAi ?? this.useBackendAi,
      backendBaseUrl: backendBaseUrl ?? this.backendBaseUrl,
      ttsSpeechRate: ttsSpeechRate ?? this.ttsSpeechRate,
      pushRecallAlerts: pushRecallAlerts ?? this.pushRecallAlerts,
      personalizedSafetyTips:
          personalizedSafetyTips ?? this.personalizedSafetyTips,
      saveLocalHistory: saveLocalHistory ?? this.saveLocalHistory,
      analyticsOptIn: analyticsOptIn ?? this.analyticsOptIn,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
      largeTextBoost: largeTextBoost ?? this.largeTextBoost,
      simplifiedLanguage: simplifiedLanguage ?? this.simplifiedLanguage,
    );
  }

  Map<String, dynamic> toJson() => {
        'preferredLanguage': preferredLanguage,
        'themePalette': themePalette,
        'useBackendAi': useBackendAi,
        'backendBaseUrl': backendBaseUrl,
        'ttsSpeechRate': ttsSpeechRate,
        'pushRecallAlerts': pushRecallAlerts,
        'personalizedSafetyTips': personalizedSafetyTips,
        'saveLocalHistory': saveLocalHistory,
        'analyticsOptIn': analyticsOptIn,
        'reducedMotion': reducedMotion,
        'highContrast': highContrast,
        'largeTextBoost': largeTextBoost,
        'simplifiedLanguage': simplifiedLanguage,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        preferredLanguage: json['preferredLanguage'] as String? ?? 'English',
        themePalette: json['themePalette'] as String? ?? 'emerald',
        useBackendAi: json['useBackendAi'] as bool? ?? true,
        backendBaseUrl: json['backendBaseUrl'] as String? ?? '',
        ttsSpeechRate: (json['ttsSpeechRate'] as num?)?.toDouble() ?? 0.34,
        pushRecallAlerts: json['pushRecallAlerts'] as bool? ?? true,
        personalizedSafetyTips: json['personalizedSafetyTips'] as bool? ?? true,
        saveLocalHistory: json['saveLocalHistory'] as bool? ?? true,
        analyticsOptIn: json['analyticsOptIn'] as bool? ?? false,
        reducedMotion: json['reducedMotion'] as bool? ?? false,
        highContrast: json['highContrast'] as bool? ?? false,
        largeTextBoost: json['largeTextBoost'] as bool? ?? false,
        simplifiedLanguage: json['simplifiedLanguage'] as bool? ?? true,
      );

  String encode() => jsonEncode(toJson());

  static AppSettings? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        preferredLanguage,
        themePalette,
        useBackendAi,
        backendBaseUrl,
        ttsSpeechRate,
        pushRecallAlerts,
        personalizedSafetyTips,
        saveLocalHistory,
        analyticsOptIn,
        reducedMotion,
        highContrast,
        largeTextBoost,
        simplifiedLanguage,
      ];
}

abstract class SettingsRepository {
  Future<ThemeMode> loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> clearAllLocalDemoData();
}

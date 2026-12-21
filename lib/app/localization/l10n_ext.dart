import 'package:material_ui/material_ui.dart';

import '../../generated/l10n/app_localizations.dart';
import '../../generated/l10n/app_localizations_en.dart';

abstract final class AppLocales {
  static const Locale english = Locale('en');
  static const Locale telugu = Locale('te');
  static const Locale hindi = Locale('hi');

  static const List<Locale> supported = [english, telugu, hindi];

  static Locale fromLanguageName(String name) {
    return switch (name.toLowerCase()) {
      'telugu' || 'te' || 'తెలుగు' => telugu,
      'hindi' || 'hi' || 'हिन्दी' => hindi,
      _ => english,
    };
  }

  static String languageNameFromLocale(Locale locale) {
    return switch (locale.languageCode) {
      'te' => 'Telugu',
      'hi' => 'Hindi',
      _ => 'English',
    };
  }
}

extension L10nBuildContext on BuildContext {
  AppLocalizations get l10n {
    return Localizations.of<AppLocalizations>(this, AppLocalizations) ??
        AppLocalizationsEn();
  }
}

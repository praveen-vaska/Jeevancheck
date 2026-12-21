import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/jc_domain_l10n.dart';
import '../../app/localization/l10n_ext.dart';
import '../../features/analysis/domain/product_risk_engine.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../mock_data/mock_ingredients.dart';
import '../../shared/models/analysis_models.dart';
import '../../shared/models/health_profile.dart';
import '../../shared/models/product_models.dart';
import 'platform_capabilities_service.dart';
import '../di/service_locator.dart';

/// Plays a concise, spoken product safety summary in the active app language
/// so users with low literacy or visual strain can hear any product card with
/// one tap.
abstract final class JCVoiceQuickHelper {
  static const _riskEngine = ProductRiskEngine();

  static String _ttsLocaleCode(String language) {
    return switch (language) {
      'Telugu' => 'te-IN',
      'Hindi' => 'hi-IN',
      _ => 'en-IN',
    };
  }

  static Future<void> speakProduct(
    BuildContext context, {
    required Product product,
    required HealthProfile profile,
    ProductAnalysisResult? analysis,
  }) async {
    final locale = Localizations.maybeLocaleOf(context) ?? AppLocales.english;
    final activeLang = AppLocales.languageNameFromLocale(locale);
    final settings = context.read<SettingsBloc>().state.settings;

    final resolvedAnalysis = analysis ??
        _riskEngine.analyze(
          product: product,
          resolvedIngredients: MockIngredients.resolve(product.ingredientIds),
          profile: profile,
        );

    final segments = JCDomainL10n.buildFullSpokenReportSegments(
      languageName: activeLang,
      product: product,
      analysis: resolvedAnalysis,
      profile: profile,
    );

    final quickSegments = segments.take(2).toList();
    if (quickSegments.isEmpty) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    final pName = JCDomainL10n.productName(context, product);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text('${context.l10n.tapToListen}: $pName'),
      ),
    );

    await sl<PlatformCapabilitiesService>().speakSegments(
      segments: quickSegments,
      languageCode: _ttsLocaleCode(activeLang),
      speechRate: settings.ttsSpeechRate,
    );
  }
}

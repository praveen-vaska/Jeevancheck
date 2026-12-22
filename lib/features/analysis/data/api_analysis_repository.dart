import '../../../core/config/app_env.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/services/offline_cache_service.dart';
import '../../../mock_data/mock_alerts.dart';
import '../../../mock_data/mock_ingredients.dart';
import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/health_profile.dart';
import '../../../shared/models/product_models.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../../settings/domain/settings_repository.dart';
import '../domain/analysis_repository.dart';
import '../domain/product_risk_engine.dart';
import 'mock_analysis_repository.dart';

/// Hybrid AnalysisRepository combining deterministic local rules with FastAPI
/// backend AI analysis and structured offline caching.
class ApiAnalysisRepository implements AnalysisRepository {
  ApiAnalysisRepository({
    required this._apiClient,
    required this._networkInfo,
    required this._cacheService,
    this.settingsRepository,
    this.riskEngine = const ProductRiskEngine(),
  }) : _localFallback = MockAnalysisRepository(riskEngine: riskEngine);

  final ApiClient _apiClient;
  final NetworkInfo _networkInfo;
  final OfflineCacheService _cacheService;
  final SettingsRepository? settingsRepository;
  final ProductRiskEngine riskEngine;
  final MockAnalysisRepository _localFallback;

  Future<bool> _isBackendEnabled() async {
    if (!AppEnv.enableBackendSync) return false;
    if (settingsRepository == null) return true;
    try {
      final settings = await settingsRepository!.loadSettings();
      if (settings.backendBaseUrl.trim().isNotEmpty) {
        _apiClient.setBaseUrl(settings.backendBaseUrl);
      }
      return settings.useBackendAi;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<ProductAnalysisResult> analyzeProduct({
    required Product product,
    required HealthProfile profile,
    List<SafetyAlertItem> activeAlerts = const [],
  }) async {
    final ingredients = await resolveIngredients(product);
    final alerts = activeAlerts.isEmpty ? MockAlerts.all : activeAlerts;
    final deterministic = riskEngine.analyze(
      product: product,
      resolvedIngredients: ingredients,
      profile: profile,
      activeAlerts: alerts,
    );

    if (!await _isBackendEnabled()) {
      return deterministic;
    }

    final connected = await _networkInfo.isConnected;
    if (!connected) {
      return deterministic;
    }

    try {
      String activeLanguage = profile.preferredLanguage;
      if (settingsRepository != null) {
        try {
          activeLanguage =
              (await settingsRepository!.loadSettings()).preferredLanguage;
        } catch (_) {}
      }

      final response = await _apiClient.post<Map<String, dynamic>>(
        '/analysis',
        data: {
          'product_id': product.id,
          'product_name': product.name,
          'manufacturer': product.brand,
          'category': product.category.name,
          'ingredients': product.rawIngredientLabels,
          'allergens': deterministic.personalized.matchedAllergens,
          'nutrition': product.nutrition == null
              ? <String, dynamic>{}
              : {
                  'serving_size': product.nutrition!.servingSizeText,
                  'energy_kcal': product.nutrition!.caloriesPerServing,
                  'carbs_g': product.nutrition!.carbsPerServingG,
                  'sugar_g': product.nutrition!.sugarPerServingG ??
                      product.nutrition!.sugarPer100G,
                  'sodium_mg': product.nutrition!.sodiumPerServingMg ??
                      product.nutrition!.sodiumPer100Mg,
                  'protein_g': product.nutrition!.proteinPerServingG,
                  'fat_g': product.nutrition!.totalFatPerServingG ??
                      product.nutrition!.totalFatPer100G,
                  'saturated_fat_g':
                      product.nutrition!.saturatedFatPerServingG ??
                          product.nutrition!.saturatedFatPer100G,
                  'fiber_g': product.nutrition!.fiberPerServingG,
                },
          'health_preferences': {
            'has_diabetes': profile.hasDiabetes,
            'has_high_blood_pressure': profile.hasHighBloodPressure,
            'has_heart_concerns': profile.hasHeartConcerns,
            'has_high_cholesterol': profile.hasHighCholesterol,
            'is_pregnant_or_nursing': profile.isPregnantOrNursing,
            'has_sensitive_skin': profile.hasSensitiveSkin,
            'dietary_preference': profile.dietaryPreference.name,
            'allergies': profile.allergies.map((a) => a.name).toList(),
            'preferred_language': activeLanguage,
          },
          'label_text': product.summary,
        },
        receiveTimeout: const Duration(seconds: 35),
      );

      final data = response.data;
      if (data != null) {
        await _cacheService.cacheAnalysisJson(product.id, data);
        final summaryFromAi = data['product_summary']?.toString().trim();
        final aiIngredients = _parseAiIngredients(
          data['ingredient_explanations'],
        );
        final nutritionInterp =
            data['nutrition_interpretation']?.toString().trim();
        final suggestedActions = (data['suggested_actions'] as List? ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final questions =
            (data['questions_for_professional'] as List? ?? const [])
                .map((e) => e.toString().trim())
                .where((e) => e.isNotEmpty)
                .toList();
        final refs = (data['evidence_references'] as List? ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final confNote = data['confidence_note']?.toString().trim();
        final providerUsed = data['ai_provider_used']?.toString().trim();

        final aiConcerns = (data['potential_concerns'] as List? ?? const [])
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .toList();
        final extraFindings = <RuleTriggerFinding>[
          ...deterministic.general.findings,
          for (int i = 0; i < aiConcerns.length; i++)
            if (!deterministic.general.findings.any(
              (f) => f.explanation.toLowerCase().contains(
                    aiConcerns[i].toLowerCase(),
                  ),
            ))
              RuleTriggerFinding(
                id: 'ai_concern_$i',
                title: aiConcerns[i],
                explanation: aiConcerns[i],
                supportingFact: providerUsed ?? 'AI Label Analysis',
                level: SafetyLevel.caution,
                isPersonalized: false,
              ),
        ];

        final mergedHeadline = (summaryFromAi != null &&
                summaryFromAi.isNotEmpty)
            ? deterministic.general.headline
            : deterministic.general.headline;

        return ProductAnalysisResult(
          productId: deterministic.productId,
          rulesVersion: '${AppConstants.rulesVersion}+ai',
          analyzedAt: DateTime.now(),
          general: GeneralAssessment(
            level: deterministic.general.level,
            clarityScore: deterministic.general.clarityScore,
            headline: mergedHeadline,
            summary: (summaryFromAi != null && summaryFromAi.isNotEmpty)
                ? summaryFromAi
                : deterministic.general.summary,
            findings: extraFindings,
            dataComplete: deterministic.general.dataComplete,
          ),
          personalized: deterministic.personalized,
          regulatory: deterministic.regulatory,
          expiryStatus: deterministic.expiryStatus,
          disclaimer: deterministic.disclaimer,
          nutritionInterpretation:
              (nutritionInterp != null && nutritionInterp.isNotEmpty)
                  ? nutritionInterp
                  : null,
          aiIngredients: aiIngredients,
          suggestedActions: suggestedActions,
          questionsForProfessional: questions,
          evidenceReferences: refs,
          aiConfidenceNote:
              (confNote != null && confNote.isNotEmpty) ? confNote : null,
          aiProviderUsed: providerUsed,
        );
      }
      return deterministic;
    } catch (_) {
      return deterministic;
    }
  }

  List<IngredientInfo> _parseAiIngredients(dynamic rawList) {
    if (rawList is! List) return const [];
    final out = <IngredientInfo>[];
    for (int i = 0; i < rawList.length; i++) {
      final item = rawList[i];
      if (item is! Map) continue;
      final name = item['name']?.toString().trim() ?? '';
      if (name.isEmpty) continue;
      final purpose = item['purpose']?.toString().trim() ?? 'Listed ingredient';
      final explanation = item['explanation']?.toString().trim() ?? '';
      final considerations = (item['considerations'] as List? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final level = considerations.isNotEmpty
          ? IngredientConcernLevel.moderate
          : IngredientConcernLevel.low;

      out.add(
        IngredientInfo(
          id: 'ai_ing_$i',
          name: name,
          simpleExplanation:
              explanation.isNotEmpty ? explanation : '$name ($purpose)',
          purpose: purpose,
          concernLevel: level,
          concerns: considerations,
          evidenceSource: 'JeevanCheck AI + Label Extraction',
        ),
      );
    }
    return out;
  }

  @override
  Future<List<IngredientInfo>> resolveIngredients(Product product) async {
    final resolved = MockIngredients.resolve(product.ingredientIds);
    if (resolved.isNotEmpty) return resolved;

    // Attempt alias resolution from raw OCR ingredients so scanned items
    // automatically link to Ingredient Explorer entries when matched.
    final matches = <IngredientInfo>[];
    final seenIds = <String>{};
    for (final raw in product.rawIngredientLabels) {
      final lower = raw.toLowerCase();
      for (final info in MockIngredients.byId.values) {
        if (seenIds.contains(info.id)) continue;
        final hitsName = lower.contains(info.name.toLowerCase());
        final hitsAlias = info.aliases.any((a) => lower.contains(a));
        if (hitsName || hitsAlias) {
          matches.add(info);
          seenIds.add(info.id);
        }
      }
    }
    return matches;
  }

  @override
  Future<String> askAiAboutProduct({
    required Product product,
    required ProductAnalysisResult analysis,
    required HealthProfile profile,
    required String question,
  }) async {
    if (await _isBackendEnabled() && await _networkInfo.isConnected) {
      try {
        final response = await _apiClient.post<Map<String, dynamic>>(
          '/analysis',
          data: {
            'product_id': product.id,
            'product_name': product.name,
            'manufacturer': product.brand,
            'category': product.category.name,
            'ingredients': product.rawIngredientLabels,
            'question': question,
            'health_preferences': {
              'has_diabetes': profile.hasDiabetes,
              'has_high_blood_pressure': profile.hasHighBloodPressure,
              'has_heart_concerns': profile.hasHeartConcerns,
              'has_high_cholesterol': profile.hasHighCholesterol,
              'is_pregnant_or_nursing': profile.isPregnantOrNursing,
              'has_sensitive_skin': profile.hasSensitiveSkin,
              'dietary_preference': profile.dietaryPreference.name,
              'allergies': profile.allergies.map((a) => a.name).toList(),
              'preferred_language': profile.preferredLanguage,
            },
          },
          receiveTimeout: const Duration(seconds: 30),
        );
        final answer = response.data?['product_summary']?.toString();
        if (answer != null && answer.isNotEmpty) {
          return answer;
        }
      } catch (_) {}
    }

    return _localFallback.askAiAboutProduct(
      product: product,
      analysis: analysis,
      profile: profile,
      question: question,
    );
  }
}

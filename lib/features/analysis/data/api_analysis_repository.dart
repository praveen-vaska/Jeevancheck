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
    this.riskEngine = const ProductRiskEngine(),
  }) : _localFallback = MockAnalysisRepository(riskEngine: riskEngine);

  final ApiClient _apiClient;
  final NetworkInfo _networkInfo;
  final OfflineCacheService _cacheService;
  final ProductRiskEngine riskEngine;
  final MockAnalysisRepository _localFallback;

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

    if (!AppEnv.enableBackendSync) {
      return deterministic;
    }

    final connected = await _networkInfo.isConnected;
    if (!connected) {
      return deterministic;
    }

    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/analysis',
        data: {
          'product_id': product.id,
          'product_name': product.name,
          'manufacturer': product.brand,
          'category': product.category.name,
          'ingredients': product.rawIngredientLabels,
          'nutrition': product.nutrition == null
              ? <String, dynamic>{}
              : {
                  'serving_size': product.nutrition!.servingSizeText,
                  'energy_kcal': product.nutrition!.caloriesPerServing,
                  'sugar_g': product.nutrition!.sugarPerServingG,
                  'sodium_mg': product.nutrition!.sodiumPerServingMg,
                  'protein_g': product.nutrition!.proteinPerServingG,
                  'fat_g': product.nutrition!.totalFatPerServingG,
                  'saturated_fat_g': product.nutrition!.saturatedFatPerServingG,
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
            'preferred_language': profile.preferredLanguage,
          },
          'label_text': product.summary,
        },
      );

      final data = response.data;
      if (data != null) {
        await _cacheService.cacheAnalysisJson(product.id, data);
        final summaryFromAi = data['product_summary']?.toString();
        if (summaryFromAi != null && summaryFromAi.isNotEmpty) {
          return ProductAnalysisResult(
            productId: deterministic.productId,
            rulesVersion: '${AppConstants.rulesVersion}+ai',
            analyzedAt: DateTime.now(),
            general: GeneralAssessment(
              level: deterministic.general.level,
              clarityScore: deterministic.general.clarityScore,
              headline: deterministic.general.headline,
              summary: summaryFromAi,
              findings: deterministic.general.findings,
              dataComplete: deterministic.general.dataComplete,
            ),
            personalized: deterministic.personalized,
            regulatory: deterministic.regulatory,
            expiryStatus: deterministic.expiryStatus,
            disclaimer: deterministic.disclaimer,
          );
        }
      }
      return deterministic;
    } catch (_) {
      return deterministic;
    }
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
    if (AppEnv.enableBackendSync && await _networkInfo.isConnected) {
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
          },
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

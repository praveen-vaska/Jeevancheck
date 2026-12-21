import '../../../core/constants/app_constants.dart';
import '../../../mock_data/mock_alerts.dart';
import '../../../mock_data/mock_ingredients.dart';
import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/health_profile.dart';
import '../../../shared/models/product_models.dart';
import '../../../shared/models/user_and_alert_models.dart';
import '../domain/analysis_repository.dart';
import '../domain/product_risk_engine.dart';

class MockAnalysisRepository implements AnalysisRepository {
  MockAnalysisRepository({
    this.riskEngine = const ProductRiskEngine(),
  });

  final ProductRiskEngine riskEngine;

  @override
  Future<ProductAnalysisResult> analyzeProduct({
    required Product product,
    required HealthProfile profile,
    List<SafetyAlertItem> activeAlerts = const [],
  }) async {
    final ingredients = await resolveIngredients(product);
    final alerts = activeAlerts.isEmpty ? MockAlerts.all : activeAlerts;
    return riskEngine.analyze(
      product: product,
      resolvedIngredients: ingredients,
      profile: profile,
      activeAlerts: alerts,
    );
  }

  @override
  Future<List<IngredientInfo>> resolveIngredients(Product product) async {
    return MockIngredients.resolve(product.ingredientIds);
  }

  @override
  Future<String> askAiAboutProduct({
    required Product product,
    required ProductAnalysisResult analysis,
    required HealthProfile profile,
    required String question,
  }) async {
    final q = question.toLowerCase();
    final ingredients = MockIngredients.resolve(product.ingredientIds);

    if (q.contains('sugar') || q.contains('diabet') || q.contains('sweet')) {
      final sugar = product.nutrition?.sugarPerServingG;
      final sugar100 = product.nutrition?.sugarPer100G;
      if (sugar == null && sugar100 == null) {
        return 'Sugar values are not completely available on this label for ${product.name}. Please verify the physical nutrition panel before relying on it.';
      }
      final note = profile.hasDiabetes
          ? 'Since your Health Profile includes diabetes awareness, compare this against the 10g demo threshold and discuss suitable serving sizes with your doctor.'
          : 'Try comparing sugar per 100g across similar ${product.category.label.toLowerCase()} products.';
      return '${product.name} lists ${sugar != null ? '${sugar.toStringAsFixed(1)}g sugar per serving' : ''}${sugar != null && sugar100 != null ? ' and ' : ''}${sugar100 != null ? '${sugar100.toStringAsFixed(1)}g per 100g' : ''}. $note';
    }

    if (q.contains('allerg') || q.contains('peanut') || q.contains('milk') || q.contains('gluten')) {
      if (analysis.personalized.matchedAllergens.isNotEmpty) {
        return 'Attention: ${product.name} matched your recorded sensitivities (${analysis.personalized.matchedAllergens.join(', ')}). Check the packaging allergen box carefully and avoid if you have severe reactions.';
      }
      final tags = ingredients.expand((i) => i.allergenTags).toSet();
      if (tags.isNotEmpty) {
        return 'No direct match was found for your active allergy list, though this product declares: ${tags.join(', ')}. Always inspect "may contain" statements on the pack.';
      }
      return 'No common major allergens from our demo ingredient table were detected for ${product.name}, though cross-contact statements should always be checked on the physical pack.';
    }

    if (q.contains('expir') || q.contains('date') || q.contains('batch')) {
      final exp = product.expiryInfo;
      if (exp == null || exp.expiryDate == null) {
        return 'An expiry date was not confidently detected in this sample record. Inspect the printed batch stamp on the physical package.';
      }
      return 'Recorded expiry status is "${analysis.expiryStatus.label}" (Batch ${exp.batchNumber ?? 'N/A'}). Verify the printed stamp on the actual container before use.';
    }

    if (q.contains('pregnan') || q.contains('child') || q.contains('kid') || q.contains('doctor')) {
      return 'For ${product.name} (${product.category.label}), ${analysis.personalized.recommendsProfessionalReview ? 'multiple profile notes recommend confirming suitability with a qualified healthcare professional.' : 'check age-specific usage guidance and discuss regular consumption with your doctor if you are pregnant, nursing, or giving this to children.'}';
    }

    if (q.contains('ingredient') || q.contains('preserv') || q.contains('additive')) {
      if (ingredients.isEmpty) {
        return 'Detailed demo ingredient cards are limited for ${product.name}. Listed text includes: ${product.rawIngredientLabels.join(', ')}.';
      }
      final highlighted = ingredients.take(2).map((i) => '${i.name}: ${i.simpleExplanation}').join(' ');
      return '$highlighted (${AppConstants.medicalDisclaimer})';
    }

    return 'Summary for ${product.name}: ${analysis.general.summary} ${analysis.personalized.summary} Ask specifically about sugar, sodium, allergens, additives, or expiry for tailored details.';
  }
}

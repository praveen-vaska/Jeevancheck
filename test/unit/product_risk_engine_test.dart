import 'package:flutter_test/flutter_test.dart';
import 'package:jeevancheck/features/analysis/domain/product_risk_engine.dart';
import 'package:jeevancheck/mock_data/mock_alerts.dart';
import 'package:jeevancheck/mock_data/mock_ingredients.dart';
import 'package:jeevancheck/mock_data/mock_products.dart';
import 'package:jeevancheck/shared/models/analysis_models.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

void main() {
  const engine = ProductRiskEngine();

  group('ProductRiskEngine', () {
    test('flags high sugar above 35g/100g and diabetes alert above 10g/serving', () {
      final chocolate = MockProducts.findById('prod_choc_01')!;
      final ingredients = MockIngredients.resolve(chocolate.ingredientIds);
      const profile = HealthProfile(hasDiabetes: true);

      final result = engine.analyze(
        product: chocolate,
        resolvedIngredients: ingredients,
        profile: profile,
      );

      expect(result.general.level, SafetyLevel.highConcern);
      expect(
        result.general.findings.any((f) => f.title.contains('High Sugar')),
        isTrue,
      );
      expect(
        result.personalized.findings.any((f) => f.title.contains('Diabetes')),
        isTrue,
      );
      expect(result.personalized.recommendsProfessionalReview, isTrue);
    });

    test('triggers blood pressure sodium alert when sodium exceeds 500mg', () {
      final noodles = MockProducts.findById('prod_noodle_03')!;
      final ingredients = MockIngredients.resolve(noodles.ingredientIds);
      const profile = HealthProfile(hasHighBloodPressure: true);

      final result = engine.analyze(
        product: noodles,
        resolvedIngredients: ingredients,
        profile: profile,
      );

      expect(result.general.level, SafetyLevel.highConcern);
      expect(
        result.personalized.findings
            .any((f) => f.title.contains('Blood Pressure')),
        isTrue,
      );
    });

    test('matches allergen aliases (Dairy -> Milk Solids) with critical severe alert', () {
      final shake = MockProducts.findById('prod_dairy_11')!;
      final ingredients = MockIngredients.resolve(shake.ingredientIds);
      const profile = HealthProfile(
        allergies: [
          AllergyEntry(name: 'Dairy', severity: AllergySeverity.severe),
        ],
      );

      final result = engine.analyze(
        product: shake,
        resolvedIngredients: ingredients,
        profile: profile,
      );

      expect(result.personalized.matchedAllergens, contains('Dairy'));
      expect(result.personalized.level, SafetyLevel.critical);
      expect(result.overallDisplayLevel, SafetyLevel.critical);
    });

    test('never classifies product with missing nutrition/OCR as safe', () {
      final trailMix = MockProducts.findById('prod_trail_07')!;
      final ingredients = MockIngredients.resolve(trailMix.ingredientIds);
      const profile = HealthProfile();

      final result = engine.analyze(
        product: trailMix,
        resolvedIngredients: ingredients,
        profile: profile,
      );

      expect(result.general.dataComplete, isFalse);
      expect(result.general.level, isNot(SafetyLevel.safe));
      expect(result.general.level, SafetyLevel.incomplete);
    });

    test('separates simulated recall status from general assessment', () {
      final babyPowder = MockProducts.findById('prod_powder_20')!;
      final ingredients = MockIngredients.resolve(babyPowder.ingredientIds);

      final result = engine.analyze(
        product: babyPowder,
        resolvedIngredients: ingredients,
        profile: const HealthProfile(),
        activeAlerts: MockAlerts.all,
      );

      expect(result.regulatory.status, RegulatoryStatusType.simulatedRecall);
      expect(result.regulatory.affectedBatch, 'LC-2024-09');
      expect(result.overallDisplayLevel, SafetyLevel.critical);
    });

    test('evaluates expiry statuses accurately relative to reference date', () {
      final ref = DateTime(2026, 11, 25);

      expect(
        engine.evaluateExpiry(
          ExpiryInfo(expiryDate: DateTime(2026, 11, 10)),
          now: ref,
        ),
        ExpiryStatus.expired,
      );
      expect(
        engine.evaluateExpiry(
          ExpiryInfo(expiryDate: DateTime(2026, 12, 10)),
          now: ref,
        ),
        ExpiryStatus.expiringSoon,
      );
      expect(
        engine.evaluateExpiry(
          ExpiryInfo(expiryDate: DateTime(2027, 4, 1)),
          now: ref,
        ),
        ExpiryStatus.valid,
      );
      expect(
        engine.evaluateExpiry(
          const ExpiryInfo(ocrDetected: false),
          now: ref,
        ),
        ExpiryStatus.notDetected,
      );
    });
  });
}

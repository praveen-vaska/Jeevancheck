import 'package:flutter_test/flutter_test.dart';
import 'package:jeevancheck/features/ocr/domain/ocr_label_parser.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

void main() {
  const parser = OcrLabelParser();

  group('OcrLabelParser', () {
    test('extracts food name, ingredients, nutrition, and allergens accurately', () {
      const sampleText = '''
Crispy Peanut Chikki
Manufactured by: CraftBite Foods
Ingredients: Roasted Peanuts, Sugar, Liquid Glucose, Jaggery
Allergen Info: Contains Peanuts
Serving Size: 1 bar (30g)
Energy: 150 kcal
Total Carbohydrate: 18g
Total Sugar: 12g
Added Sugar: 10g
Protein: 4.5g
Total Fat: 7g
Saturated Fat: 1.5g
Sodium: 25mg
Dietary Fiber: 1.8g
Mfg: 09/2026
Exp: 06/2027
Batch No: PC-402
''';

      final parsed = parser.parse(
        rawText: sampleText,
        category: ProductCategory.food,
      );

      expect(parsed.productName, 'Crispy Peanut Chikki');
      expect(parsed.manufacturer, 'CraftBite Foods');
      expect(parsed.ingredients, containsAll(['Roasted Peanuts', 'Sugar', 'Jaggery']));
      expect(parsed.allergens, contains('Peanuts'));
      expect(parsed.caloriesKcal, 150);
      expect(parsed.carbsG, 18);
      expect(parsed.sugarG, 12);
      expect(parsed.addedSugarG, 10);
      expect(parsed.proteinG, 4.5);
      expect(parsed.totalFatG, 7);
      expect(parsed.saturatedFatG, 1.5);
      expect(parsed.sodiumMg, 25);
      expect(parsed.fiberG, 1.8);
      expect(parsed.batchNumber, 'PC-402');
      expect(parsed.expiryDate?.year, 2027);
      expect(parsed.expiryDate?.month, 6);
    });

    test('never invents missing nutrition values when absent from label', () {
      const sampleText = '''
Herbal Glow Face Serum
Ingredients: Aqua, Niacinamide, Glycerin, Fragrance
Directions: Apply 2 drops to clean skin nightly.
Warning: For external use only. Avoid eye contact.
Exp: 11/2027
''';

      final parsed = parser.parse(
        rawText: sampleText,
        category: ProductCategory.cosmetics,
      );

      expect(parsed.caloriesKcal, isNull);
      expect(parsed.sugarG, isNull);
      expect(parsed.sodiumMg, isNull);
      expect(parsed.cosmeticWarnings, contains('external use only'));
      expect(parsed.usageInstructions, contains('2 drops'));
    });

    test('extracts medicine strength, active ingredients, and dosage', () {
      const medText = '''
ReliefCold Cough Syrup 100ml
Active Ingredients: Dextromethorphan HBr 15mg/5ml, Chlorpheniramine
Dosage: Take 5ml every 6-8 hours or as directed by physician.
Batch: RC-991
Exp: 10/2027
''';

      final parsed = parser.parse(
        rawText: medText,
        category: ProductCategory.medicines,
      );

      expect(parsed.strength, contains('15mg/5ml'));
      expect(parsed.activeIngredients, isNotEmpty);
      expect(parsed.dosageInstructions, contains('5ml every 6-8 hours'));
      expect(parsed.batchNumber, 'RC-991');
    });

    test('flags quality warning and requires manual review on sparse OCR text', () {
      final parsed = parser.parse(
        rawText: 'blur text',
        category: ProductCategory.food,
      );

      expect(parsed.qualityWarnings, isNotEmpty);
      expect(parsed.requiresManualReview, isTrue);
    });

    test('skips FSSAI/MRP headers and parses tabular nutrition formats', () {
      const tableText = '''
FSSAI Lic. No.
Net Wt
NutriCrunch Oats Cookies
Ingredients: Whole Grain Oats, Rolled Wheat, Cane Sugar, Butter
Energy (kcal) | 450
Carbohydrates (g) | 62.5
Total Sugars (g) | 18.0
Sodium (mg) | 240
''';

      final parsed = parser.parse(
        rawText: tableText,
        category: ProductCategory.food,
      );

      expect(parsed.productName, 'NutriCrunch Oats Cookies');
      expect(parsed.caloriesKcal, 450);
      expect(parsed.carbsG, 62.5);
      expect(parsed.sugarG, 18.0);
      expect(parsed.sodiumMg, 240);
    });
  });
}

import '../shared/models/user_and_alert_models.dart';

abstract final class MockAlerts {
  static final List<SafetyAlertItem> all = [
    SafetyAlertItem(
      id: 'alert_demo_01',
      title: 'Sample Recall Simulation: SoftCloud Baby Powder Batch LC-2024-09',
      description:
          'Simulated demonstration recall notice: Batch LC-2024-09 shows an illustrative moisture-clumping quality flag in this demo environment. Not a real-world brand recall.',
      type: SafetyAlertType.verifiedRecall,
      source: 'JeevanCheck Sample Registry (Simulated Notice)',
      publishedAt: DateTime(2026, 11, 22, 9, 30),
      isOfficialNotice: true,
      affectedProductId: 'prod_powder_20',
      affectedBatch: 'LC-2024-09',
    ),
    SafetyAlertItem(
      id: 'alert_demo_02',
      title: 'Demo Safety Advisory: High-Caffeine Beverages & Youth Labeling',
      description:
          'Illustrative advisory reminding consumers to review total caffeine mg per can and pediatric/pregnancy warnings on energy beverages.',
      type: SafetyAlertType.officialWarning,
      source: 'Food Labeling Awareness Bulletin (Demo)',
      publishedAt: DateTime(2026, 11, 20, 14, 15),
      isOfficialNotice: true,
      affectedProductId: 'prod_energy_10',
      affectedBatch: 'VL-ER-640',
    ),
    SafetyAlertItem(
      id: 'alert_demo_03',
      title: 'Saved Product Update: SunOrchard Nectar Claim Note',
      description:
          'Ingredient clarity note added explaining 18% fruit concentrate vs added cane sugar on front-of-pack "100% Natural" claims.',
      type: SafetyAlertType.savedProductUpdate,
      source: 'JeevanCheck Label Clarity Team',
      publishedAt: DateTime(2026, 11, 18, 11, 0),
      isOfficialNotice: false,
      affectedProductId: 'prod_juice_04',
    ),
    SafetyAlertItem(
      id: 'alert_demo_04',
      title: 'Consumer Awareness: Checking Expiry & Batch Codes Before Purchase',
      description:
          'Always verify manufactured and best-before stamps directly on the physical seal, especially on discounted seasonal packs.',
      type: SafetyAlertType.generalAwareness,
      source: 'NyayaGuide Educational Series',
      publishedAt: DateTime(2026, 11, 15, 10, 0),
      isOfficialNotice: false,
    ),
    SafetyAlertItem(
      id: 'alert_demo_05',
      title: 'App Update: Multilingual Voice & Expiry Scanner Ready',
      description:
          'Try asking JeevanCheck questions in English, Hindi, or Telugu using the Voice Assistant.',
      type: SafetyAlertType.appNotification,
      source: 'JeevanCheck App',
      publishedAt: DateTime(2026, 11, 12, 8, 45),
      isOfficialNotice: false,
    ),
  ];
}

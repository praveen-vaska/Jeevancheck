import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/health_profile.dart';
import '../../../shared/models/product_models.dart';
import '../../../shared/models/user_and_alert_models.dart';

abstract class AnalysisRepository {
  Future<ProductAnalysisResult> analyzeProduct({
    required Product product,
    required HealthProfile profile,
    List<SafetyAlertItem> activeAlerts = const [],
  });

  Future<List<IngredientInfo>> resolveIngredients(Product product);

  Future<String> askAiAboutProduct({
    required Product product,
    required ProductAnalysisResult analysis,
    required HealthProfile profile,
    required String question,
  });
}

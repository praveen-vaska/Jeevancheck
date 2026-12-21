import '../../../shared/models/analysis_models.dart';
import '../../../shared/models/product_models.dart';
import '../../analysis/domain/product_risk_engine.dart';
import '../domain/expiry_repository.dart';

class MockExpiryRepository implements ExpiryRepository {
  MockExpiryRepository({this.riskEngine = const ProductRiskEngine()});

  final ProductRiskEngine riskEngine;

  @override
  Future<ExpiryCheckRecord> simulatePackagingScan(String sampleKey) async {
    final now = DateTime.now();
    switch (sampleKey) {
      case 'expired':
        final exp = now.subtract(const Duration(days: 15));
        return ExpiryCheckRecord(
          id: 'exp_sim_1',
          productLabel: 'CrispWave Classic Salted Chips (Sample)',
          status: riskEngine.evaluateExpiry(
            ExpiryInfo(expiryDate: exp, ocrDetected: true, ocrConfidence: 0.91),
            now: now,
          ),
          isOcrSource: true,
          ocrConfidence: 0.91,
          isConfirmedByUser: false,
          manufacturedDate: now.subtract(const Duration(days: 195)),
          expiryDate: exp,
          batchNumber: 'SP-CS-771',
        );
      case 'expiring_soon':
        final exp = now.add(const Duration(days: 14));
        return ExpiryCheckRecord(
          id: 'exp_sim_2',
          productLabel: 'SoothEx Dry Cough Syrup (Sample)',
          status: riskEngine.evaluateExpiry(
            ExpiryInfo(expiryDate: exp, ocrDetected: true, ocrConfidence: 0.88),
            now: now,
          ),
          isOcrSource: true,
          ocrConfidence: 0.88,
          isConfirmedByUser: false,
          manufacturedDate: now.subtract(const Duration(days: 350)),
          expiryDate: exp,
          batchNumber: 'RM-SX-332',
        );
      case 'uncertain':
        return const ExpiryCheckRecord(
          id: 'exp_sim_3',
          productLabel: 'Faded Foil Pouch (Low OCR Sample)',
          status: ExpiryStatus.notDetected,
          isOcrSource: true,
          ocrConfidence: 0.48,
          isConfirmedByUser: false,
          batchNumber: 'UNCERTAIN-09',
        );
      default:
        final exp = now.add(const Duration(days: 220));
        return ExpiryCheckRecord(
          id: 'exp_sim_4',
          productLabel: 'HydraPlus Oral Rehydration Drink (Sample)',
          status: riskEngine.evaluateExpiry(
            ExpiryInfo(expiryDate: exp, ocrDetected: true, ocrConfidence: 0.96),
            now: now,
          ),
          isOcrSource: true,
          ocrConfidence: 0.96,
          isConfirmedByUser: false,
          manufacturedDate: now.subtract(const Duration(days: 45)),
          expiryDate: exp,
          batchNumber: 'CH-OR-310',
        );
    }
  }

  @override
  Future<ExpiryCheckRecord> analyzeUploadedImage(String? path) async {
    return simulatePackagingScan('uncertain');
  }
}

import 'package:equatable/equatable.dart';

import '../../../shared/models/analysis_models.dart';

class ExpiryCheckRecord extends Equatable {
  const ExpiryCheckRecord({
    required this.id,
    required this.productLabel,
    required this.status,
    required this.isOcrSource,
    required this.ocrConfidence,
    required this.isConfirmedByUser,
    this.manufacturedDate,
    this.expiryDate,
    this.batchNumber,
  });

  final String id;
  final String productLabel;
  final ExpiryStatus status;
  final bool isOcrSource;
  final double ocrConfidence;
  final bool isConfirmedByUser;
  final DateTime? manufacturedDate;
  final DateTime? expiryDate;
  final String? batchNumber;

  @override
  List<Object?> get props => [
        id,
        productLabel,
        status,
        isOcrSource,
        ocrConfidence,
        isConfirmedByUser,
        manufacturedDate,
        expiryDate,
        batchNumber,
      ];
}

abstract class ExpiryRepository {
  Future<ExpiryCheckRecord> simulatePackagingScan(String sampleKey);
  Future<ExpiryCheckRecord> analyzeUploadedImage(String? path);
}

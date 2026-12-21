import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/analysis/domain/product_risk_engine.dart';
import 'package:jeevancheck/features/expiry_checker/domain/expiry_repository.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

sealed class ExpiryCheckerEvent extends Equatable {
  const ExpiryCheckerEvent();
  @override
  List<Object?> get props => [];
}

class ExpirySampleScanned extends ExpiryCheckerEvent {
  const ExpirySampleScanned(this.sampleKey);
  final String sampleKey;
  @override
  List<Object?> get props => [sampleKey];
}

class ExpiryImageUploaded extends ExpiryCheckerEvent {
  const ExpiryImageUploaded(this.filePath);
  final String? filePath;
  @override
  List<Object?> get props => [filePath];
}

class ExpiryManualChecked extends ExpiryCheckerEvent {
  const ExpiryManualChecked({
    required this.productLabel,
    required this.expiryDate,
    this.manufacturedDate,
    this.batchNumber,
  });

  final String productLabel;
  final DateTime expiryDate;
  final DateTime? manufacturedDate;
  final String? batchNumber;

  @override
  List<Object?> get props => [
        productLabel,
        expiryDate,
        manufacturedDate,
        batchNumber,
      ];
}

class ExpiryConfirmedByUser extends ExpiryCheckerEvent {
  const ExpiryConfirmedByUser();
}

class ExpiryCheckerState extends Equatable {
  const ExpiryCheckerState({
    this.isChecking = false,
    this.currentRecord,
    this.recentChecks = const [],
  });

  final bool isChecking;
  final ExpiryCheckRecord? currentRecord;
  final List<ExpiryCheckRecord> recentChecks;

  @override
  List<Object?> get props => [isChecking, currentRecord, recentChecks];
}

class ExpiryCheckerBloc
    extends Bloc<ExpiryCheckerEvent, ExpiryCheckerState> {
  ExpiryCheckerBloc({
    required this._repository,
    this.riskEngine = const ProductRiskEngine(),
  })  : super(const ExpiryCheckerState()) {
    on<ExpirySampleScanned>(_onScan);
    on<ExpiryImageUploaded>(_onUpload);
    on<ExpiryManualChecked>(_onManual);
    on<ExpiryConfirmedByUser>(_onConfirm);
  }

  final ExpiryRepository _repository;
  final ProductRiskEngine riskEngine;

  Future<void> _onScan(
    ExpirySampleScanned event,
    Emitter<ExpiryCheckerState> emit,
  ) async {
    emit(ExpiryCheckerState(
      isChecking: true,
      currentRecord: state.currentRecord,
      recentChecks: state.recentChecks,
    ));
    final record = await _repository.simulatePackagingScan(event.sampleKey);
    emit(ExpiryCheckerState(
      isChecking: false,
      currentRecord: record,
      recentChecks: [record, ...state.recentChecks.take(4)],
    ));
  }

  Future<void> _onUpload(
    ExpiryImageUploaded event,
    Emitter<ExpiryCheckerState> emit,
  ) async {
    emit(ExpiryCheckerState(
      isChecking: true,
      currentRecord: state.currentRecord,
      recentChecks: state.recentChecks,
    ));
    final record = await _repository.analyzeUploadedImage(event.filePath);
    emit(ExpiryCheckerState(
      isChecking: false,
      currentRecord: record,
      recentChecks: [record, ...state.recentChecks.take(4)],
    ));
  }

  void _onManual(
    ExpiryManualChecked event,
    Emitter<ExpiryCheckerState> emit,
  ) {
    final status = riskEngine.evaluateExpiry(
      ExpiryInfo(
        manufacturedDate: event.manufacturedDate,
        expiryDate: event.expiryDate,
        batchNumber: event.batchNumber,
        ocrDetected: true,
        ocrConfidence: 1.0,
      ),
    );
    final record = ExpiryCheckRecord(
      id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
      productLabel: event.productLabel.trim().isEmpty
          ? 'Manual Product Check'
          : event.productLabel.trim(),
      status: status,
      isOcrSource: false,
      ocrConfidence: 1.0,
      isConfirmedByUser: true,
      manufacturedDate: event.manufacturedDate,
      expiryDate: event.expiryDate,
      batchNumber: event.batchNumber,
    );
    emit(ExpiryCheckerState(
      isChecking: false,
      currentRecord: record,
      recentChecks: [record, ...state.recentChecks.take(4)],
    ));
  }

  void _onConfirm(
    ExpiryConfirmedByUser event,
    Emitter<ExpiryCheckerState> emit,
  ) {
    final current = state.currentRecord;
    if (current == null) return;
    final confirmed = ExpiryCheckRecord(
      id: current.id,
      productLabel: current.productLabel,
      status: current.status,
      isOcrSource: current.isOcrSource,
      ocrConfidence: current.ocrConfidence,
      isConfirmedByUser: true,
      manufacturedDate: current.manufacturedDate,
      expiryDate: current.expiryDate,
      batchNumber: current.batchNumber,
    );
    emit(ExpiryCheckerState(
      isChecking: false,
      currentRecord: confirmed,
      recentChecks: state.recentChecks,
    ));
  }
}

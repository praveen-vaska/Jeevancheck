import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:jeevancheck/features/scanner/domain/scanner_repository.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

enum ScannerStatus {
  idle,
  scanning,
  analyzing,
  reviewRequired,
  ready,
  failure,
}

sealed class ScannerEvent extends Equatable {
  const ScannerEvent();
  @override
  List<Object?> get props => [];
}

class ScannerModeChanged extends ScannerEvent {
  const ScannerModeChanged(this.mode);
  final ScanInputMode mode;
  @override
  List<Object?> get props => [mode];
}

class ScannerCategoryChanged extends ScannerEvent {
  const ScannerCategoryChanged(this.category);
  final ProductCategory category;
  @override
  List<Object?> get props => [category];
}

class ScannerTorchToggled extends ScannerEvent {
  const ScannerTorchToggled();
}

class ScannerBarcodeDetected extends ScannerEvent {
  const ScannerBarcodeDetected(this.barcode);
  final String barcode;
  @override
  List<Object?> get props => [barcode];
}

class ScannerSampleScanTriggered extends ScannerEvent {
  const ScannerSampleScanTriggered({this.category});
  final ProductCategory? category;
  @override
  List<Object?> get props => [category];
}

class ScannerImageUploadTriggered extends ScannerEvent {
  const ScannerImageUploadTriggered({this.filePath});
  final String? filePath;
  @override
  List<Object?> get props => [filePath];
}

class ScannerManualLookupSubmitted extends ScannerEvent {
  const ScannerManualLookupSubmitted(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class ScannerExtractedInfoConfirmed extends ScannerEvent {
  const ScannerExtractedInfoConfirmed({required this.editedIngredientsText});
  final String editedIngredientsText;
  @override
  List<Object?> get props => [editedIngredientsText];
}

class ScannerReset extends ScannerEvent {
  const ScannerReset();
}

class ScannerState extends Equatable {
  const ScannerState({
    this.status = ScannerStatus.idle,
    this.mode = ScanInputMode.barcode,
    this.selectedCategory = ProductCategory.food,
    this.torchEnabled = false,
    this.stageMessage = 'Align barcode or ingredient label inside the frame',
    this.outcome,
    this.errorMessage,
  });

  final ScannerStatus status;
  final ScanInputMode mode;
  final ProductCategory selectedCategory;
  final bool torchEnabled;
  final String stageMessage;
  final ScannerLookupOutcome? outcome;
  final String? errorMessage;

  ScannerState copyWith({
    ScannerStatus? status,
    ScanInputMode? mode,
    ProductCategory? selectedCategory,
    bool? torchEnabled,
    String? stageMessage,
    ScannerLookupOutcome? outcome,
    bool clearOutcome = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ScannerState(
      status: status ?? this.status,
      mode: mode ?? this.mode,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      torchEnabled: torchEnabled ?? this.torchEnabled,
      stageMessage: stageMessage ?? this.stageMessage,
      outcome: clearOutcome ? null : (outcome ?? this.outcome),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        mode,
        selectedCategory,
        torchEnabled,
        stageMessage,
        outcome,
        errorMessage,
      ];
}

class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  ScannerBloc(this._repository) : super(const ScannerState()) {
    on<ScannerModeChanged>(_onMode);
    on<ScannerCategoryChanged>(_onCategory);
    on<ScannerTorchToggled>(_onTorch);
    on<ScannerBarcodeDetected>(_onBarcode);
    on<ScannerSampleScanTriggered>(_onSampleScan);
    on<ScannerImageUploadTriggered>(_onUpload);
    on<ScannerManualLookupSubmitted>(_onManual);
    on<ScannerExtractedInfoConfirmed>(_onConfirmReview);
    on<ScannerReset>(_onReset);
  }

  final ScannerRepository _repository;

  void _onMode(ScannerModeChanged event, Emitter<ScannerState> emit) {
    emit(state.copyWith(mode: event.mode, clearError: true));
  }

  void _onCategory(ScannerCategoryChanged event, Emitter<ScannerState> emit) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  void _onTorch(ScannerTorchToggled event, Emitter<ScannerState> emit) {
    emit(state.copyWith(torchEnabled: !state.torchEnabled));
  }

  Future<void> _onBarcode(
    ScannerBarcodeDetected event,
    Emitter<ScannerState> emit,
  ) async {
    await _runScan(
      emit,
      () => _repository.scanByBarcode(event.barcode),
      stageText: 'Reading barcode & fetching sample label...',
    );
  }

  Future<void> _onSampleScan(
    ScannerSampleScanTriggered event,
    Emitter<ScannerState> emit,
  ) async {
    final category = event.category ?? state.selectedCategory;
    await _runScan(
      emit,
      () => _repository.scanByCategorySample(category),
      stageText: 'Extracting ${category.label.toLowerCase()} ingredients...',
    );
  }

  Future<void> _onUpload(
    ScannerImageUploadTriggered event,
    Emitter<ScannerState> emit,
  ) async {
    await _runScan(
      emit,
      () => _repository.scanUploadedImage(event.filePath),
      stageText: 'Running simulated OCR on selected image...',
    );
  }

  Future<void> _onManual(
    ScannerManualLookupSubmitted event,
    Emitter<ScannerState> emit,
  ) async {
    if (event.query.trim().isEmpty) {
      emit(state.copyWith(
        status: ScannerStatus.failure,
        errorMessage: 'Please enter a product name, brand, or barcode.',
      ));
      return;
    }
    await _runScan(
      emit,
      () => _repository.lookupByName(event.query),
      stageText: 'Matching product in demo catalog...',
    );
  }

  Future<void> _runScan(
    Emitter<ScannerState> emit,
    Future<ScannerLookupOutcome> Function() task, {
    required String stageText,
  }) async {
    emit(state.copyWith(
      status: ScannerStatus.scanning,
      stageMessage: stageText,
      clearError: true,
    ));
    try {
      final outcome = await task();
      emit(state.copyWith(
        status: ScannerStatus.analyzing,
        stageMessage: 'Running JeevanCheck rules engine...',
      ));
      emit(state.copyWith(
        status: outcome.requiresUserReview
            ? ScannerStatus.reviewRequired
            : ScannerStatus.ready,
        outcome: outcome,
        stageMessage: outcome.requiresUserReview
            ? 'Low OCR confidence — please review extracted text'
            : 'Product identified and analyzed',
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ScannerStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onConfirmReview(
    ScannerExtractedInfoConfirmed event,
    Emitter<ScannerState> emit,
  ) {
    final current = state.outcome;
    if (current == null) return;
    final editedList = event.editedIngredientsText
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final updatedProduct = Product(
      id: current.product.id,
      name: current.product.name,
      brand: current.product.brand,
      category: current.product.category,
      visualShape: current.product.visualShape,
      barcode: current.product.barcode,
      summary: current.product.summary,
      ingredientIds: current.product.ingredientIds,
      rawIngredientLabels:
          editedList.isEmpty ? current.product.rawIngredientLabels : editedList,
      additives: current.product.additives,
      dataSource: 'User-Verified OCR (Demo)',
      lastUpdated: DateTime.now(),
      verificationStatus: DataVerificationStatus.communityUnverified,
      ocrConfidence: 0.85,
      nutrition: current.product.nutrition,
      expiryInfo: current.product.expiryInfo,
      claims: current.product.claims,
      missingInformation: current.product.missingInformation,
      usageGuidance: current.product.usageGuidance,
      isPopular: current.product.isPopular,
      demoNoticeBatch: current.product.demoNoticeBatch,
      accentHex: current.product.accentHex,
    );

    emit(state.copyWith(
      status: ScannerStatus.ready,
      outcome: ScannerLookupOutcome(
        product: updatedProduct,
        extractedIngredients: updatedProduct.rawIngredientLabels,
        extractedNutritionSummary: current.extractedNutritionSummary,
        ocrConfidence: 0.85,
        requiresUserReview: false,
        detectedExpiry: current.detectedExpiry,
        scanMethod: '${current.scanMethod} (Reviewed)',
      ),
      stageMessage: 'Extracted details confirmed by user',
    ));
  }

  void _onReset(ScannerReset event, Emitter<ScannerState> emit) {
    emit(const ScannerState());
  }
}

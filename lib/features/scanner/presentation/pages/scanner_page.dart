import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/platform_capabilities_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_product_image.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../mock_data/mock_products.dart';
import '../../../../shared/models/product_models.dart';
import '../../../../shared/models/user_and_alert_models.dart';
import '../../../analysis/domain/product_risk_engine.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../../../home/presentation/bloc/home_bloc.dart';
import '../../../ocr/data/mlkit_ocr_service.dart';
import '../../../ocr/domain/ocr_models.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../domain/scanner_repository.dart';
import '../bloc/scanner_bloc.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({
    super.key,
    this.initialMode = ScanInputMode.barcode,
    this.initialCategory,
  });

  final ScanInputMode initialMode;
  final ProductCategory? initialCategory;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanLineController;
  final TextEditingController _manualController = TextEditingController();
  final TextEditingController _reviewIngredientsController =
      TextEditingController();
  bool _useLiveCamera = false;
  bool _cameraPermissionGranted = true;
  bool _isRunningOcr = false;
  MobileScannerController? _mobileScannerController;

  @override
  void initState() {
    super.initState();
    _scanLineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );
    final bloc = context.read<ScannerBloc>();
    bloc.add(ScannerModeChanged(widget.initialMode));
    if (widget.initialCategory != null) {
      bloc.add(ScannerCategoryChanged(widget.initialCategory!));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_useLiveCamera || AnimationConfig.reduceMotion(context)) {
      _scanLineController.stop();
      _scanLineController.value = 0.5;
    } else if (!_scanLineController.isAnimating) {
      _scanLineController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _scanLineController.dispose();
    _manualController.dispose();
    _reviewIngredientsController.dispose();
    _mobileScannerController?.dispose();
    super.dispose();
  }

  Future<void> _handleCaptureAndOcr({required bool fromCamera}) async {
    final caps = sl<PlatformCapabilitiesService>();
    final ocr = sl<MlKitOcrService>();
    final selectedCategory = context.read<ScannerBloc>().state.selectedCategory;
    final settings = context.read<SettingsBloc>().state.settings;
    sl<ApiClient>().setBaseUrl(settings.backendBaseUrl);

    if (fromCamera) {
      final granted = await caps.ensureCameraPermission();
      if (!mounted) return;
      if (!granted) {
        setState(() => _cameraPermissionGranted = false);
        return;
      }
    }

    final path = fromCamera
        ? await caps.capturePhotoFromCamera()
        : await caps.pickImagePath();
    if (!mounted) return;

    if (path == null) {
      if (!fromCamera) {
        context.read<ScannerBloc>().add(const ScannerImageUploadTriggered());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Camera capture unavailable on this device. You can simulate a scan or enter label text manually.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _isRunningOcr = true);
    try {
      final parsed = await ocr.extractWithBackendOrLocal(
        filePath: path,
        category: selectedCategory,
        apiClient: sl<ApiClient>(),
        networkInfo: sl<NetworkInfo>(),
        useBackendAi: settings.useBackendAi,
        preferredLanguage: settings.preferredLanguage,
        scanMethod: fromCamera ? 'Camera Scan' : 'Gallery Scan',
        preferDevanagari: settings.preferredLanguage == 'Hindi',
      );
      if (!mounted) return;
      context.push('/ocr/review', extra: parsed);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isRunningOcr = false);
    }
  }

  Future<void> _toggleLiveCamera() async {
    final caps = sl<PlatformCapabilitiesService>();
    if (!caps.supportsLiveCamera) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Live camera stream runs on mobile; use sample scans or manual lookup here.',
          ),
        ),
      );
      return;
    }
    final granted = await caps.ensureCameraPermission();
    if (!mounted) return;
    if (!granted) {
      setState(() => _cameraPermissionGranted = false);
      return;
    }
    setState(() {
      _cameraPermissionGranted = true;
      _useLiveCamera = !_useLiveCamera;
      if (_useLiveCamera && _mobileScannerController == null) {
        _mobileScannerController = MobileScannerController(
          formats: const [
            BarcodeFormat.ean13,
            BarcodeFormat.ean8,
            BarcodeFormat.upcA,
            BarcodeFormat.upcE,
            BarcodeFormat.qrCode,
          ],
        );
      }
    });
    if (_useLiveCamera && !AnimationConfig.reduceMotion(context)) {
      _scanLineController.repeat(reverse: true);
    } else {
      _scanLineController.stop();
    }
  }

  void _openOcrReviewFromOutcome(ScannerLookupOutcome outcome) {
    final p = outcome.product;
    final draft = OcrParsedLabel(
      rawText: p.rawIngredientLabels.join(', '),
      category: p.category,
      confidence: outcome.ocrConfidence,
      productName: p.name,
      manufacturer: p.brand,
      ingredients: outcome.extractedIngredients,
      servingSize: p.nutrition?.servingSizeText,
      caloriesKcal: p.nutrition?.caloriesPerServing,
      carbsG: p.nutrition?.carbsPerServingG,
      sugarG: p.nutrition?.sugarPerServingG,
      sodiumMg: p.nutrition?.sodiumPerServingMg,
      proteinG: p.nutrition?.proteinPerServingG,
      totalFatG: p.nutrition?.totalFatPerServingG,
      saturatedFatG: p.nutrition?.saturatedFatPerServingG,
      fiberG: p.nutrition?.fiberPerServingG,
      expiryDate: outcome.detectedExpiry,
      batchNumber: p.expiryInfo?.batchNumber,
      scanMethod: outcome.scanMethod,
    );
    context.push('/ocr/review', extra: draft);
  }

  void _openAnalysis(ScannerLookupOutcome outcome) {
    final profile = context.read<HealthProfileBloc>().state.profile;
    const engine = ProductRiskEngine();
    final analysis = engine.analyze(
      product: outcome.product,
      resolvedIngredients: MockIngredients.resolve(
        outcome.product.ingredientIds,
      ),
      profile: profile,
    );

    context.read<HistoryBloc>().add(
      HistoryEntryRecorded(
        ScanHistoryEntry(
          id: 'hist_${DateTime.now().millisecondsSinceEpoch}',
          productId: outcome.product.id,
          productName: outcome.product.name,
          brand: outcome.product.brand,
          category: outcome.product.category,
          generalLevel: analysis.general.level,
          hasPersonalizedAlert: analysis.personalized.hasAlerts,
          scannedAt: DateTime.now(),
          scanMethod: outcome.scanMethod,
        ),
      ),
    );
    context.read<HomeBloc>().add(const HomeDashboardLoaded());

    if (outcome.requiresUserReview) {
      context.push(
        '/analysis/result/${outcome.product.id}',
        extra: outcome.product,
      );
    } else {
      context.push('/analysis/result/${outcome.product.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: BlocConsumer<ScannerBloc, ScannerState>(
        listenWhen: (prev, curr) => prev.outcome != curr.outcome,
        listener: (context, state) {
          if (state.outcome != null) {
            _reviewIngredientsController.text = state
                .outcome!
                .extractedIngredients
                .join(', ');
          }
        },
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JCFullBleedArchHeader(
                      gradient: JCGradients.appArch(
                        colors,
                        Theme.of(context).brightness == Brightness.dark,
                      ),
                      archDepth: 18,
                      bottomPadding: 14,
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              LucideIcons.scanLine,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              context.l10n.scannerTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (state.outcome != null)
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => context.read<ScannerBloc>().add(
                                const ScannerReset(),
                              ),
                              icon: const Icon(LucideIcons.rotateCcw, size: 15),
                              label: Text(context.l10n.resetFilterLabel),
                            ),
                        ],
                      ),
                    ),
                    ResponsiveConstrainedContainer(
                      padding: EdgeInsets.fromLTRB(
                        pagePad.left,
                        AppSpacing.md + 4,
                        pagePad.right,
                        104 + bottomInset,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildEntryCards(
                            context,
                            state: state,
                            colors: colors,
                            textTheme: textTheme,
                          ),
                          const SizedBox(height: AppSpacing.base),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final mode in ScanInputMode.values) ...[
                                  ChoiceChip(
                                    avatar: Icon(_modeIcon(mode), size: 15),
                                    label: Text(
                                      JCDomainL10n.scanInputMode(context, mode),
                                    ),
                                    selected: state.mode == mode,
                                    onSelected: (_) {
                                      context.read<ScannerBloc>().add(
                                        ScannerModeChanged(mode),
                                      );
                                      if (mode == ScanInputMode.uploadImage) {
                                        _handleCaptureAndOcr(fromCamera: false);
                                      }
                                    },
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ResponsiveLayout(
                            builder: (context, sizeClass, _) {
                              final isWide =
                                  sizeClass == WindowSizeClass.expanded ||
                                  sizeClass == WindowSizeClass.largeDesktop ||
                                  sizeClass == WindowSizeClass.extraLarge;
                              if (isWide) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: _buildCameraOrInputPanel(
                                        context,
                                        state: state,
                                        colors: colors,
                                        textTheme: textTheme,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xl),
                                    Expanded(
                                      flex: 6,
                                      child: _buildResultOrGuidePanel(
                                        context,
                                        state: state,
                                        colors: colors,
                                        textTheme: textTheme,
                                      ),
                                    ),
                                  ],
                                );
                              }
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildCameraOrInputPanel(
                                    context,
                                    state: state,
                                    colors: colors,
                                    textTheme: textTheme,
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  _buildResultOrGuidePanel(
                                    context,
                                    state: state,
                                    colors: colors,
                                    textTheme: textTheme,
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEntryCards(
    BuildContext context, {
    required ScannerState state,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    return ResponsiveWrapGrid(
      compactColumns: 3,
      mediumColumns: 3,
      expandedColumns: 3,
      largeColumns: 3,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        AppCard(
          onTap: () {
            context.read<ScannerBloc>().add(
              const ScannerModeChanged(ScanInputMode.labelOcr),
            );
            _handleCaptureAndOcr(fromCamera: true);
          },
          gradient: JCGradients.categoryTile(
            colors.heroStart,
            colors,
            Theme.of(context).brightness == Brightness.dark,
          ),
          borderColor: colors.heroStart.withValues(alpha: 0.28),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.heroStart,
                    colors.heroEnd,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  LucideIcons.camera,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.modeCamera,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        AppCard(
          onTap: () {
            context.read<ScannerBloc>().add(
              const ScannerModeChanged(ScanInputMode.uploadImage),
            );
            _handleCaptureAndOcr(fromCamera: false);
          },
          gradient: JCGradients.categoryTile(
            colors.brand,
            colors,
            Theme.of(context).brightness == Brightness.dark,
          ),
          borderColor: colors.brand.withValues(alpha: 0.28),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.brand,
                    colors.accentTeal,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  LucideIcons.imagePlus,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.modeGallery,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        AppCard(
          onTap: () => context.push(
            '/ocr/review',
            extra: OcrParsedLabel(
              rawText: '',
              category: state.selectedCategory,
              confidence: 0.9,
              scanMethod: 'Manual Label Entry',
            ),
          ),
          gradient: JCGradients.categoryTile(
            colors.brandSecondary,
            colors,
            Theme.of(context).brightness == Brightness.dark,
          ),
          borderColor: colors.brandSecondary.withValues(alpha: 0.28),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.brandDeep,
                    colors.brandSecondary,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  LucideIcons.filePenLine,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.modeBarcode,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: colors.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _modeIcon(ScanInputMode mode) {
    return switch (mode) {
      ScanInputMode.barcode => LucideIcons.scanBarcode,
      ScanInputMode.labelOcr => LucideIcons.fileText,
      ScanInputMode.uploadImage => LucideIcons.imagePlus,
      ScanInputMode.manualName => LucideIcons.keyboard,
    };
  }

  Widget _buildCameraOrInputPanel(
    BuildContext context, {
    required ScannerState state,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final isBusy =
        _isRunningOcr ||
        state.status == ScannerStatus.scanning ||
        state.status == ScannerStatus.analyzing;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.mode == ScanInputMode.manualName) ...[
            JCSearchBar(
              controller: _manualController,
              hintText: 'Type name, brand, or barcode...',
              onSubmitted: (q) => context.read<ScannerBloc>().add(
                ScannerManualLookupSubmitted(q),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            JCPrimaryButton(
              label: 'Check Product',
              icon: LucideIcons.searchCheck,
              expand: true,
              isLoading: isBusy,
              onPressed: () => context.read<ScannerBloc>().add(
                ScannerManualLookupSubmitted(_manualController.text),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text('Tap a Sample Barcode', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final sample in MockProducts.all.take(4))
                  ActionChip(
                    avatar: const Icon(LucideIcons.barcode, size: 15),
                    label: Text(sample.name.split(' ').first),
                    onPressed: () {
                      _manualController.text = sample.barcode;
                      context.read<ScannerBloc>().add(
                        ScannerBarcodeDetected(sample.barcode),
                      );
                    },
                  ),
              ],
            ),
          ] else ...[
            _buildScannerViewfinder(context, state: state, colors: colors),
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in ProductCategory.values) ...[
                    ChoiceChip(
                      label: Text(JCDomainL10n.category(context, cat)),
                      selected: state.selectedCategory == cat,
                      onSelected: (_) => context.read<ScannerBloc>().add(
                        ScannerCategoryChanged(cat),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                JCPrimaryButton(
                  label: isBusy ? 'Scanning...' : context.l10n.modeCamera,
                  icon: LucideIcons.camera,
                  isLoading: isBusy,
                  onPressed: () => _handleCaptureAndOcr(fromCamera: true),
                ),
                JCSecondaryButton(
                  label: _useLiveCamera ? 'Stop Camera' : 'Live Barcode',
                  icon: _useLiveCamera
                      ? LucideIcons.videoOff
                      : LucideIcons.scanBarcode,
                  onPressed: _toggleLiveCamera,
                ),
                if (isBusy)
                  JCSecondaryButton(
                    label: 'Cancel',
                    onPressed: () =>
                        context.read<ScannerBloc>().add(const ScannerReset()),
                  )
                else if (_useLiveCamera) ...[
                  JCIconButton(
                    icon: state.torchEnabled
                        ? LucideIcons.flashlight
                        : LucideIcons.flashlightOff,
                    tooltip: 'Flash',
                    onPressed: () {
                      _mobileScannerController?.toggleTorch();
                      context.read<ScannerBloc>().add(
                        const ScannerTorchToggled(),
                      );
                    },
                  ),
                  JCIconButton(
                    icon: LucideIcons.refreshCw,
                    tooltip: 'Switch Camera',
                    onPressed: () {
                      _mobileScannerController?.switchCamera();
                    },
                  ),
                ],
              ],
            ),
          ],
          if (!_cameraPermissionGranted) ...[
            const SizedBox(height: AppSpacing.md),
            const JCDisclaimerBanner(
              isWarning: true,
              shortTitle:
                  'Camera permission needed — upload a photo or grant access',
              text: 'Camera access was denied. You can upload a label photo from your gallery or enable camera permission in system settings.',
            ),
            const SizedBox(height: AppSpacing.xs),
            TextButton.icon(
              onPressed: openAppSettings,
              icon: const Icon(LucideIcons.settings, size: 16),
              label: const Text('Open App Settings'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScannerViewfinder(
    BuildContext context, {
    required ScannerState state,
    required JCColorTokens colors,
  }) {
    final reduceMotion = AnimationConfig.reduceMotion(context);
    return AspectRatio(
      aspectRatio: 1.32,
      child: ClipRRect(
        borderRadius: AppRadius.xlAll,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0D1A15),
            borderRadius: AppRadius.xlAll,
            border: Border.all(color: colors.brand.withValues(alpha: 0.45)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_useLiveCamera && _mobileScannerController != null) ...[
                MobileScanner(
                  controller: _mobileScannerController!,
                  errorBuilder: (ctx, err) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _cameraPermissionGranted) {
                        setState(() => _cameraPermissionGranted = false);
                      }
                    });
                    return const Center(
                      child: Text(
                        'Camera unavailable',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  },
                  onDetect: (capture) {
                    final code = capture.barcodes.firstOrNull?.rawValue;
                    if (code != null && code.isNotEmpty) {
                      context.read<ScannerBloc>().add(
                        ScannerBarcodeDetected(code),
                      );
                    }
                  },
                ),
                CustomPaint(
                  painter: _ScannerCornerFramePainter(
                    accentColor: colors.accentTeal,
                  ),
                ),
                if (!reduceMotion)
                  AnimatedBuilder(
                    animation: _scanLineController,
                    builder: (context, _) {
                      return Align(
                        alignment: Alignment(
                          0,
                          -0.65 + (_scanLineController.value * 1.3),
                        ),
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 34),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                colors.accentTeal,
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ] else
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _handleCaptureAndOcr(fromCamera: true),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colors.brandSoft, colors.subtleSurface],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.base),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: colors.brand,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: colors.brand.withValues(
                                        alpha: 0.25,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  state.mode == ScanInputMode.barcode
                                      ? LucideIcons.scanBarcode
                                      : LucideIcons.camera,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm + 2),
                              Text(
                                context.l10n.modeCamera,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.tapToListen == 'Tap to Listen'
                                    ? 'Tap here to open camera & read packet label'
                                    : context.l10n.homeHeroDescription,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultOrGuidePanel(
    BuildContext context, {
    required ScannerState state,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    if (_isRunningOcr ||
        state.status == ScannerStatus.scanning ||
        state.status == ScannerStatus.analyzing) {
      return AppCard(
        gradient: JCGradients.healthBanner(
          colors,
          Theme.of(context).brightness == Brightness.dark,
        ),
        borderColor: colors.brand.withValues(alpha: 0.28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                JCPulseGlow(
                  glowColor: colors.brand,
                  reduceMotion: AnimationConfig.reduceMotion(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: JCGradients.iconSphere(
                        colors.heroStart,
                        colors.heroEnd,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.sparkles,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isRunningOcr
                            ? 'Reading Label with AI Vision...'
                            : state.stageMessage,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_isRunningOcr)
                        Text(
                          'Extracting ingredients, nutrition & expiry cleanly',
                          style: textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            const JCSkeletonLoader(height: 82),
            const SizedBox(height: AppSpacing.md),
            const JCSkeletonLoader(height: 110),
          ],
        ),
      );
    }

    if (state.status == ScannerStatus.failure) {
      return JCErrorState(
        title: 'Scan Interrupted',
        message: state.errorMessage ?? 'Please retry.',
        onRetry: () => context.read<ScannerBloc>().add(const ScannerReset()),
      );
    }

    final outcome = state.outcome;
    if (outcome == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.popularIngredients, style: textTheme.titleMedium),
            const SizedBox(height: 6),
            JCSecondaryButton(
              label: JCDomainL10n.simulateCategoryScanLabel(
                context,
                state.selectedCategory,
              ),
              icon: LucideIcons.sparkles,
              expand: true,
              onPressed: () => context.read<ScannerBloc>().add(
                const ScannerSampleScanTriggered(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(LucideIcons.cookie, size: 15),
                  label: Text(
                    JCDomainL10n.langCode(context) == 'en'
                        ? 'Chocolate Bar'
                        : JCDomainL10n.productName(
                            context,
                            MockProducts.all.firstWhere(
                              (p) => p.id == 'prod_choc_01',
                            ),
                          ),
                  ),
                  onPressed: () => context.read<ScannerBloc>().add(
                    const ScannerBarcodeDetected('8901001001011'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(LucideIcons.flame, size: 15),
                  label: Text(
                    JCDomainL10n.langCode(context) == 'en'
                        ? 'Instant Noodles'
                        : JCDomainL10n.productName(
                            context,
                            MockProducts.all.firstWhere(
                              (p) => p.id == 'prod_noodle_03',
                            ),
                          ),
                  ),
                  onPressed: () => context.read<ScannerBloc>().add(
                    const ScannerBarcodeDetected('8901001001035'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(LucideIcons.pill, size: 15),
                  label: Text(
                    JCDomainL10n.langCode(context) == 'en'
                        ? 'Cough Syrup'
                        : JCDomainL10n.productName(
                            context,
                            MockProducts.all.firstWhere(
                              (p) => p.id == 'prod_syrup_12',
                            ),
                          ),
                  ),
                  onPressed: () => context.read<ScannerBloc>().add(
                    const ScannerBarcodeDetected('8901003001127'),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(LucideIcons.fileWarning, size: 15),
                  label: Text(
                    JCDomainL10n.langCode(context) == 'en'
                        ? 'Blurry Label Test'
                        : context.l10n.verifyLabelTitle,
                  ),
                  onPressed: () => context.read<ScannerBloc>().add(
                    const ScannerImageUploadTriggered(),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final product = outcome.product;
    final confPct = (outcome.ocrConfidence * 100).round();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              JCProductImage(
                product: product,
                width: 72,
                height: 72,
                showCategoryTag: false,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: outcome.requiresUserReview
                            ? colors.cautionContainer
                            : colors.safeContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        outcome.requiresUserReview
                            ? '${context.l10n.verifyLabelTitle} ($confPct%)'
                            : '${context.l10n.confidencePrefix}: $confPct%',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: outcome.requiresUserReview
                              ? colors.caution
                              : colors.safe,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      JCDomainL10n.productName(context, product),
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      '${JCDomainL10n.productBrand(context, product)} • ${JCDomainL10n.category(context, product.category)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (outcome.detectedExpiry != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Chip(
                avatar: const Icon(LucideIcons.calendarClock, size: 15),
                label: Text(
                  '${context.l10n.expiryLabel}: ${JCDomainL10n.localizedShortDate(context, outcome.detectedExpiry!)}',
                ),
              ),
            ),
          if (outcome.requiresUserReview) ...[
            JCDisclaimerBanner(
              isWarning: true,
              shortTitle: context.l10n.verifyLabelTitle,
              text: context.l10n.verifyLabelSub,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _reviewIngredientsController,
              label: context.l10n.ingredientsCsvLabel,
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),
            JCPrimaryButton(
              label: context.l10n.analyzeProductBtn,
              icon: LucideIcons.circleCheck,
              expand: true,
              onPressed: () {
                context.read<ScannerBloc>().add(
                  ScannerExtractedInfoConfirmed(
                    editedIngredientsText: _reviewIngredientsController.text,
                  ),
                );
              },
            ),
          ] else ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final ing in outcome.extractedIngredients.take(5))
                  Chip(label: Text(ing)),
              ],
            ),
            const SizedBox(height: AppSpacing.base),
            JCPrimaryButton(
              label: JCDomainL10n.langCode(context) == 'en'
                  ? 'Open Full Product Analysis'
                  : context.l10n.viewFullAnalysis,
              icon: LucideIcons.arrowRight,
              expand: true,
              onPressed: () => _openAnalysis(outcome),
            ),
            const SizedBox(height: AppSpacing.sm),
            JCSecondaryButton(
              label: context.l10n.verifyLabelTitle,
              icon: LucideIcons.pencil,
              expand: true,
              onPressed: () => _openOcrReviewFromOutcome(outcome),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScannerCornerFramePainter extends CustomPainter {
  _ScannerCornerFramePainter({required this.accentColor});

  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    const pad = 28.0;
    const corner = 24.0;
    const left = pad;
    const top = pad;
    final right = size.width - pad;
    final bottom = size.height - pad - 24;

    canvas.drawPath(
      Path()
        ..moveTo(left, top + corner)
        ..lineTo(left, top)
        ..lineTo(left + corner, top),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - corner, top)
        ..lineTo(right, top)
        ..lineTo(right, top + corner),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - corner)
        ..lineTo(left, bottom)
        ..lineTo(left + corner, bottom),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(right - corner, bottom)
        ..lineTo(right, bottom)
        ..lineTo(right, bottom - corner),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ScannerCornerFramePainter oldDelegate) =>
      oldDelegate.accentColor != accentColor;
}

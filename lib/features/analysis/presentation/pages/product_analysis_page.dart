import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/platform_capabilities_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_product_image.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../shared/models/analysis_models.dart';
import '../../../../shared/models/product_models.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../notifications/presentation/bloc/notification_bloc.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../bloc/analysis_bloc.dart';

class ProductAnalysisPage extends StatefulWidget {
  const ProductAnalysisPage({
    super.key,
    required this.productId,
    this.customProduct,
  });

  final String productId;
  final Product? customProduct;

  @override
  State<ProductAnalysisPage> createState() => _ProductAnalysisPageState();
}

enum _TtsPlayerState { stopped, playing, paused }

class _ProductAnalysisPageState extends State<ProductAnalysisPage> {
  final TextEditingController _askAiController = TextEditingController();
  _TtsPlayerState _ttsState = _TtsPlayerState.stopped;
  String _ttsLanguage = 'English';
  bool _ttsOverridden = false;
  int _ttsSegIndex = 0;
  int _ttsSegTotal = 0;

  @override
  void initState() {
    super.initState();
    _ttsLanguage = context
        .read<SettingsBloc>()
        .state
        .settings
        .preferredLanguage;
    _triggerAnalysis();
  }

  @override
  void didUpdateWidget(ProductAnalysisPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productId != widget.productId ||
        oldWidget.customProduct != widget.customProduct) {
      _triggerAnalysis();
    }
  }

  void _triggerAnalysis() {
    final profile = context.read<HealthProfileBloc>().state.profile;
    final alerts = context.read<NotificationBloc>().state.alerts;
    if (widget.customProduct != null) {
      context.read<AnalysisBloc>().add(
        AnalysisCustomProductRequested(
          product: widget.customProduct!,
          profile: profile,
          activeAlerts: alerts,
        ),
      );
    } else {
      context.read<AnalysisBloc>().add(
        AnalysisRequested(
          productId: widget.productId,
          profile: profile,
          activeAlerts: alerts,
        ),
      );
    }
  }

  @override
  void dispose() {
    _askAiController.dispose();
    sl<PlatformCapabilitiesService>().stopSpeaking();
    super.dispose();
  }

  String _ttsLocaleCode(String language) {
    return switch (language) {
      'Telugu' => 'te-IN',
      'Hindi' => 'hi-IN',
      _ => 'en-IN',
    };
  }

  Future<void> _playAudioSummary(
    Product product,
    ProductAnalysisResult analysis, {
    List<IngredientInfo> resolvedIngredients = const [],
  }) async {
    final settings = context.read<SettingsBloc>().state.settings;
    final profile = context.read<HealthProfileBloc>().state.profile;
    final activeLang = _ttsOverridden
        ? _ttsLanguage
        : settings.preferredLanguage;
    final segments = JCDomainL10n.buildFullSpokenReportSegments(
      languageName: activeLang,
      product: product,
      analysis: analysis,
      profile: profile,
      resolvedIngredients: resolvedIngredients.isEmpty ? null : resolvedIngredients,
    );
    setState(() {
      _ttsLanguage = activeLang;
      _ttsState = _TtsPlayerState.playing;
      _ttsSegIndex = 1;
      _ttsSegTotal = segments.length;
    });
    await sl<PlatformCapabilitiesService>().speakSegments(
      segments: segments,
      languageCode: _ttsLocaleCode(activeLang),
      speechRate: settings.ttsSpeechRate,
      onSegmentChanged: (index, total) {
        if (mounted) {
          setState(() {
            _ttsSegIndex = index + 1;
            _ttsSegTotal = total;
          });
        }
      },
      onComplete: () {
        if (mounted) {
          setState(() {
            _ttsState = _TtsPlayerState.stopped;
            _ttsSegIndex = 0;
          });
        }
      },
    );
  }

  Future<void> _resumeAudio() async {
    setState(() => _ttsState = _TtsPlayerState.playing);
    await sl<PlatformCapabilitiesService>().resumeSpeaking(
      onSegmentChanged: (index, total) {
        if (mounted) {
          setState(() {
            _ttsSegIndex = index + 1;
            _ttsSegTotal = total;
          });
        }
      },
      onComplete: () {
        if (mounted) {
          setState(() {
            _ttsState = _TtsPlayerState.stopped;
            _ttsSegIndex = 0;
          });
        }
      },
    );
  }

  Future<void> _pauseAudio() async {
    await sl<PlatformCapabilitiesService>().pauseSpeaking();
    if (mounted) setState(() => _ttsState = _TtsPlayerState.paused);
  }

  Future<void> _stopAudio() async {
    await sl<PlatformCapabilitiesService>().stopSpeaking();
    if (mounted) {
      setState(() {
        _ttsState = _TtsPlayerState.stopped;
        _ttsSegIndex = 0;
      });
    }
  }

  String _verdictTitle(BuildContext context, SafetyLevel level) {
    final l10n = context.l10n;
    return switch (level) {
      SafetyLevel.safe => l10n.verdictSafe,
      SafetyLevel.caution => l10n.verdictCaution,
      SafetyLevel.highConcern ||
      SafetyLevel.critical => l10n.verdictNotRecommended,
      SafetyLevel.incomplete => l10n.verdictIncomplete,
    };
  }

  void _showAskAiSheet(
    BuildContext context,
    Product product,
    ProductAnalysisResult analysis,
  ) {
    final l10n = context.l10n;
    final pName = JCDomainL10n.productName(context, product);
    showJCBottomSheet<void>(
      context,
      title: '${l10n.askAiTitle} • $pName',
      child: BlocBuilder<AnalysisBloc, AnalysisState>(
        builder: (context, state) {
          final profile = context.read<HealthProfileBloc>().state.profile;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final prompt in [
                    l10n.askAiPromptSugar,
                    l10n.askAiPromptAllergies,
                    l10n.askAiPromptAdditives,
                    l10n.askAiPromptExpiry,
                  ])
                    ActionChip(
                      label: Text(prompt),
                      onPressed: () {
                        _askAiController.text = prompt;
                        context.read<AnalysisBloc>().add(
                          AnalysisAskAiSubmitted(
                            question: prompt,
                            profile: profile,
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _askAiController,
                      hintText: l10n.askAiInputHint,
                      onSubmitted: (q) => context.read<AnalysisBloc>().add(
                        AnalysisAskAiSubmitted(question: q, profile: profile),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  JCPrimaryButton(
                    label: l10n.askActionButton,
                    icon: LucideIcons.sparkles,
                    isLoading: state.isAskingAi,
                    onPressed: () => context.read<AnalysisBloc>().add(
                      AnalysisAskAiSubmitted(
                        question: _askAiController.text,
                        profile: profile,
                      ),
                    ),
                  ),
                ],
              ),
              if (state.aiAnswer != null) ...[
                const SizedBox(height: AppSpacing.base),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: context.jcColors.brandSoft,
                    borderRadius: AppRadius.lgAll,
                  ),
                  child: Text(
                    JCDomainL10n.localizedAskAiAnswer(
                      context,
                      product: product,
                      analysis: analysis,
                      profile: profile,
                      question: state.lastQuestion ?? _askAiController.text,
                      englishFallback: state.aiAnswer!,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _showReportDialog(BuildContext context, Product product) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.reportLabelChangeTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: AppTextField(
            controller: controller,
            hintText: l10n.reportLabelHint,
            maxLines: 3,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.sendButton),
          ),
        ],
      ),
    );
    controller.dispose();
    if (submitted != null && submitted.isNotEmpty && context.mounted) {
      context.read<ProductBloc>().add(
        ProductIncorrectInfoReported(productId: product.id, note: submitted),
      );
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.feedbackRecordedMsg)));
    }
  }

  Future<void> _shareReport(
    BuildContext context,
    Product product,
    ProductAnalysisResult analysis,
  ) async {
    final l10n = context.l10n;
    final profile = context.read<HealthProfileBloc>().state.profile;
    final pName = JCDomainL10n.productName(context, product);
    final pBrand = JCDomainL10n.productBrand(context, product);
    final reportText =
        '''
${l10n.appName} — ${l10n.medicalDisclaimerShort}
$pName ($pBrand)
${_verdictTitle(context, analysis.overallDisplayLevel)}
${JCDomainL10n.personalizedSummary(context, analysis.personalized, profile)}
${l10n.sourcePrefix}: ${JCDomainL10n.dataSource(context, product)}
''';

    try {
      await SharePlus.instance.share(
        ShareParams(text: reportText, subject: '${l10n.appName} — $pName'),
      );
    } catch (_) {
      if (!context.mounted) return;
      showJCBottomSheet<void>(
        context,
        title: l10n.shareSummaryTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: context.jcColors.subtleSurface,
                borderRadius: AppRadius.mdAll,
              ),
              child: SelectableText(
                reportText,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            JCPrimaryButton(
              label: l10n.copySummaryButton,
              icon: LucideIcons.copy,
              expand: true,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: reportText));
                if (!context.mounted) return;
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.copiedToClipboardMsg)),
                );
              },
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.reducedMotion,
    );
    final savedIds = context.select<ProductBloc, Set<String>>(
      (b) => b.state.savedIds,
    );

    return BlocListener<HealthProfileBloc, HealthProfileState>(
      listener: (context, _) => _triggerAnalysis(),
      child: BlocBuilder<AnalysisBloc, AnalysisState>(
        builder: (context, state) {
          if (state.isLoading) {
            return Scaffold(
              appBar: JCCustomAppBar(
                title: l10n.productIntelligenceTitle,
                actions: [
                  IconButton(
                    tooltip: l10n.compareLabel,
                    icon: const Icon(LucideIcons.gitCompareArrows),
                    onPressed: () =>
                        context.push('/product/compare?id=${widget.productId}'),
                  ),
                ],
              ),
              body: SafeArea(
                child: ListView(
                  padding: context.adaptivePagePadding,
                  children: const [
                    JCSkeletonLoader(height: 110),
                    SizedBox(height: 16),
                    JCSkeletonLoader(height: 160),
                    SizedBox(height: 16),
                    JCSkeletonLoader(height: 140),
                  ],
                ),
              ),
            );
          }

          if (state.errorMessage != null ||
              state.product == null ||
              state.result == null) {
            return Scaffold(
              appBar: JCCustomAppBar(title: l10n.productIntelligenceTitle),
              body: SafeArea(
                child: JCErrorState(
                  title: l10n.couldNotLoadProduct,
                  message: state.errorMessage ?? l10n.noItemsFound,
                  onRetry: _triggerAnalysis,
                ),
              ),
            );
          }

          final product = state.product!;
          final analysis = state.result!;
          final isSaved = savedIds.contains(product.id);
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final pagePad = context.adaptivePagePadding;
          final bottomInset = MediaQuery.paddingOf(context).bottom;

          return Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JCFullBleedArchHeader(
                        gradient: JCGradients.appArch(colors, isDark),
                        archDepth: 18,
                        bottomPadding: 14,
                        child: Row(
                          children: [
                            if (context.canPop()) ...[
                              IconButton.filledTonal(
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.18),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(
                                  LucideIcons.arrowLeft,
                                  size: 19,
                                ),
                                onPressed: () => context.pop(),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                            ],
                            Expanded(
                              child: Text(
                                l10n.productIntelligenceTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.18),
                                foregroundColor: Colors.white,
                              ),
                              tooltip: l10n.compareLabel,
                              icon: const Icon(
                                LucideIcons.gitCompareArrows,
                                size: 18,
                              ),
                              onPressed: () => context.push(
                                '/product/compare?id=${widget.productId}',
                              ),
                            ),
                          ],
                        ),
                      ),
                      ResponsiveConstrainedContainer(
                        padding: EdgeInsets.fromLTRB(
                          pagePad.left,
                          AppSpacing.md,
                          pagePad.right,
                          bottomInset + AppSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            JCStaggeredEntrance(
                              index: 0,
                              reduceMotion: reduceMotion,
                              child: _buildProductHeader(
                                context,
                                product: product,
                                analysis: analysis,
                                isSaved: isSaved,
                                colors: colors,
                                textTheme: textTheme,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _buildMainVerdictCard(
                              context,
                              product: product,
                              analysis: analysis,
                              resolvedIngredients: state.ingredients,
                              colors: colors,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _buildActionStrip(
                              context,
                              product: product,
                              analysis: analysis,
                              resolvedIngredients: state.ingredients,
                              isSaved: isSaved,
                            ),
                            if (_ttsState != _TtsPlayerState.stopped) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _buildTtsControlsBar(
                                context,
                                product: product,
                                analysis: analysis,
                                resolvedIngredients: state.ingredients,
                                colors: colors,
                                textTheme: textTheme,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            if (product.category ==
                                ProductCategory.medicines) ...[
                              _buildMedicineModule(
                                context,
                                product: product,
                                analysis: analysis,
                                colors: colors,
                                textTheme: textTheme,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            if (product.category == ProductCategory.cosmetics ||
                                product.category ==
                                    ProductCategory.personalCare) ...[
                              _buildCosmeticModule(
                                context,
                                product: product,
                                analysis: analysis,
                                colors: colors,
                                textTheme: textTheme,
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            ResponsiveLayout(
                              builder: (context, sizeClass, _) {
                                final twoColumns =
                                    sizeClass == WindowSizeClass.expanded ||
                                    sizeClass ==
                                        WindowSizeClass.largeDesktop ||
                                    sizeClass == WindowSizeClass.extraLarge;
                                final generalCard = _buildGeneralSection(
                                  context,
                                  product: product,
                                  analysis: analysis,
                                  reduceMotion: reduceMotion,
                                );
                                final personalizedCard =
                                    _buildPersonalizedSection(
                                      context,
                                      product: product,
                                      analysis: analysis,
                                    );

                                if (twoColumns) {
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(flex: 6, child: generalCard),
                                      const SizedBox(width: AppSpacing.xl),
                                      Expanded(
                                        flex: 5,
                                        child: personalizedCard,
                                      ),
                                    ],
                                  );
                                }

                                return Column(
                                  children: [
                                    personalizedCard,
                                    const SizedBox(height: AppSpacing.lg),
                                    generalCard,
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildIngredientsSection(
                              context,
                              product: product,
                              ingredients: state.ingredients,
                              matchedAllergens:
                                  analysis.personalized.matchedAllergens,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildAiRecommendationsSection(
                              context,
                              product: product,
                              analysis: analysis,
                              colors: colors,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            _buildCompactReliabilityStrip(
                              context,
                              product: product,
                              analysis: analysis,
                              colors: colors,
                              textTheme: textTheme,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            JCDisclaimerBanner(
                              shortTitle: context.l10n.medicalDisclaimerShort,
                              text: context.l10n.medicalDisclaimerFull,
                            ),
                            const SizedBox(height: AppSpacing.base),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductHeader(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required bool isSaved,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final levelFg = analysis.overallDisplayLevel.foreground(colors);
    final levelBg = analysis.overallDisplayLevel.background(colors);
    final cleanBrand = JCDomainL10n.productBrand(context, product)
        .replaceAll(' (Demo)', '')
        .replaceAll(' (డెమో)', '')
        .replaceAll(' (डेमो)', '')
        .trim();

    return AppCard(
      gradient: JCGradients.statusWash(levelFg, levelBg, colors, isDark),
      borderColor: levelFg.withValues(alpha: 0.30),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          JCProductImage(
            product: product,
            width: 82,
            height: 82,
            showCategoryTag: false,
            heroTag: 'explore_${product.id}',
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    JCRiskBadge(level: analysis.overallDisplayLevel),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colors.divider.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        JCDomainL10n.category(context, product.category),
                        style: textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  JCDomainL10n.productName(context, product),
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$cleanBrand • ${context.l10n.scannedPrefix} ${JCDomainL10n.localizedShortDate(context, analysis.analyzedAt)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isSaved
                ? context.l10n.savedTooltip
                : context.l10n.saveTooltip,
            icon: Icon(
              isSaved ? Icons.bookmark : Icons.bookmark_border,
              color: isSaved ? colors.brand : colors.secondaryText,
            ),
            onPressed: () =>
                context.read<ProductBloc>().add(ProductSaveToggled(product.id)),
          ),
        ],
      ),
    );
  }

  Widget _buildMainVerdictCard(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required List<IngredientInfo> resolvedIngredients,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final level = analysis.overallDisplayLevel;
    final confPct = (product.ocrConfidence * 100).round();
    final resolvedIngs = MockIngredients.resolve(product.ingredientIds);
    final keyReasons = <String>[
      ...analysis.personalized.findings.map(
        (f) => JCDomainL10n.findingTitle(
          context,
          f,
          product: product,
          ingredients: resolvedIngs,
        ),
      ),
      ...analysis.general.findings
          .take(2)
          .map(
            (f) => JCDomainL10n.findingTitle(
              context,
              f,
              product: product,
              ingredients: resolvedIngs,
            ),
          ),
    ];

    return StatusCard(
      badgeText: '${JCDomainL10n.safetyShort(context, level)} • $confPct%',
      title: _verdictTitle(context, level),
      description: l10n.medicalDisclaimerShort,
      verdictColor: level.foreground(colors),
      verdictBackground: level.background(colors),
      icon: level.icon,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (keyReasons.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final r in keyReasons.take(3))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(r, style: textTheme.labelMedium),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: level.foreground(colors),
              foregroundColor: Colors.white,
              minimumSize: const Size(48, 44),
            ),
            onPressed: _ttsState == _TtsPlayerState.playing
                ? _stopAudio
                : () => _playAudioSummary(
                      product,
                      analysis,
                      resolvedIngredients: resolvedIngredients,
                    ),
            icon: Icon(
              _ttsState == _TtsPlayerState.playing
                  ? LucideIcons.square
                  : LucideIcons.volume2,
              size: 18,
            ),
            label: Text(
              _ttsState == _TtsPlayerState.playing
                  ? l10n.stopListening
                  : l10n.listenToAnalysis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionStrip(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required List<IngredientInfo> resolvedIngredients,
    required bool isSaved,
  }) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          JCPrimaryButton(
            label: isSaved ? l10n.savedProductDone : l10n.saveProduct,
            icon: isSaved ? LucideIcons.bookmarkCheck : LucideIcons.bookmark,
            onPressed: () =>
                context.read<ProductBloc>().add(ProductSaveToggled(product.id)),
          ),
          const SizedBox(width: 8),
          JCSecondaryButton(
            label: l10n.scanAnother,
            icon: LucideIcons.scanLine,
            onPressed: () => context.go('/scanner'),
          ),
          const SizedBox(width: 8),
          JCSecondaryButton(
            label: l10n.listenToAnalysis,
            icon: LucideIcons.volume2,
            onPressed: () => _playAudioSummary(
              product,
              analysis,
              resolvedIngredients: resolvedIngredients,
            ),
          ),
          const SizedBox(width: 8),
          JCSecondaryButton(
            label: l10n.shareResult,
            icon: LucideIcons.share2,
            onPressed: () => _shareReport(context, product, analysis),
          ),
          const SizedBox(width: 8),
          JCSecondaryButton(
            label: l10n.askAiTitle,
            icon: LucideIcons.sparkles,
            onPressed: () => _showAskAiSheet(context, product, analysis),
          ),
          const SizedBox(width: 8),
          JCSecondaryButton(
            label: l10n.reportActionLabel,
            icon: LucideIcons.flag,
            onPressed: () => _showReportDialog(context, product),
          ),
        ],
      ),
    );
  }

  Widget _buildTtsControlsBar(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required List<IngredientInfo> resolvedIngredients,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsBloc>().state.settings;
    return AppCard(
      gradient: JCGradients.healthBanner(colors, isDark),
      borderColor: colors.brand.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.heroStart,
                    colors.heroEnd,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.volume2,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  _ttsSegTotal > 0 && _ttsSegIndex > 0
                      ? '${JCDomainL10n.localizedLanguageName(context, _ttsLanguage)} • ${l10n.readingSectionProgress} $_ttsSegIndex/$_ttsSegTotal'
                      : JCDomainL10n.localizedLanguageName(
                          context,
                          _ttsLanguage,
                        ),
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.brandDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (_ttsState == _TtsPlayerState.playing)
                FilledButton.tonalIcon(
                  onPressed: _pauseAudio,
                  icon: const Icon(LucideIcons.pause, size: 15),
                  label: Text(l10n.pauseLabel),
                )
              else
                FilledButton.icon(
                  onPressed: _resumeAudio,
                  icon: const Icon(LucideIcons.play, size: 15),
                  label: Text(l10n.resumeLabel),
                ),
              OutlinedButton.icon(
                onPressed: _stopAudio,
                icon: const Icon(LucideIcons.square, size: 14),
                label: Text(l10n.stopListening),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.brand.withValues(alpha: 0.18),
                  ),
                ),
                child: DropdownButton<String>(
                  value: _ttsLanguage,
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  items: [
                    DropdownMenuItem(
                      value: 'English',
                      child: Text(
                        JCDomainL10n.localizedLanguageName(context, 'English'),
                      ),
                    ),
                    const DropdownMenuItem(
                      value: 'Telugu',
                      child: Text('తెలుగు'),
                    ),
                    const DropdownMenuItem(
                      value: 'Hindi',
                      child: Text('हिन्दी'),
                    ),
                  ],
                  onChanged: (lang) {
                    if (lang != null) {
                      setState(() {
                        _ttsLanguage = lang;
                        _ttsOverridden = true;
                      });
                      _playAudioSummary(
                        product,
                        analysis,
                        resolvedIngredients: resolvedIngredients,
                      );
                    }
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: colors.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.brand.withValues(alpha: 0.18),
                  ),
                ),
                child: DropdownButton<double>(
                  value: (settings.ttsSpeechRate <= 0.30)
                      ? 0.28
                      : (settings.ttsSpeechRate <= 0.38 ? 0.34 : 0.42),
                  underline: const SizedBox.shrink(),
                  isDense: true,
                  items: [
                    DropdownMenuItem(
                      value: 0.28,
                      child: Text(l10n.voiceSpeedSlow),
                    ),
                    DropdownMenuItem(
                      value: 0.34,
                      child: Text(l10n.voiceSpeedCalm),
                    ),
                    DropdownMenuItem(
                      value: 0.42,
                      child: Text(l10n.voiceSpeedNormal),
                    ),
                  ],
                  onChanged: (rate) {
                    if (rate != null) {
                      context.read<SettingsBloc>().add(
                        SettingsUpdated(settings.copyWith(ttsSpeechRate: rate)),
                      );
                      _playAudioSummary(
                        product,
                        analysis,
                        resolvedIngredients: resolvedIngredients,
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMedicineModule(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final resolvedIngs = MockIngredients.resolve(product.ingredientIds);
    final localizedIngs = resolvedIngs.isNotEmpty
        ? resolvedIngs
              .map((e) => JCDomainL10n.ingredientName(context, e))
              .join(', ')
        : product.rawIngredientLabels.join(', ');
    final usage = JCDomainL10n.productUsage(context, product);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      gradient: JCGradients.statusWash(
        colors.info,
        colors.infoContainer,
        colors,
        isDark,
      ),
      borderColor: colors.info.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.info,
                    Color.lerp(colors.info, Colors.black, 0.16)!,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  LucideIcons.pill,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.medicineLabelInfoTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${l10n.activeIngredientsLabelText}: $localizedIngs',
            style: textTheme.bodyMedium,
          ),
          if (usage != null) ...[
            const SizedBox(height: 4),
            Text(
              '${l10n.printedPackageGuidance}: $usage',
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 4),
          Text(
            '${l10n.manufacturerLabel}: ${JCDomainL10n.productBrand(context, product)} • ${l10n.batchLabel}: ${product.expiryInfo?.batchNumber ?? l10n.checkPackLabel} • ${l10n.expiryLabel}: ${product.expiryInfo?.expiryDate != null ? JCDomainL10n.localizedShortDate(context, product.expiryInfo!.expiryDate!) : l10n.checkPackLabel}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          JCDisclaimerBanner(
            isWarning: true,
            icon: LucideIcons.stethoscope,
            shortTitle: l10n.medicineBannerShort,
            text: l10n.medicineDisclaimerFull,
          ),
        ],
      ),
    );
  }

  Widget _buildCosmeticModule(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final usage = JCDomainL10n.productUsage(context, product);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      gradient: JCGradients.statusWash(
        colors.caution,
        colors.cautionContainer,
        colors,
        isDark,
      ),
      borderColor: colors.caution.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.caution,
                    Color.lerp(colors.caution, Colors.black, 0.16)!,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  LucideIcons.sparkles,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.cosmeticLabelInfoTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (usage != null) Text(usage, style: textTheme.bodyMedium),
          const SizedBox(height: 4),
          Text(
            '${l10n.manufacturerLabel}: ${JCDomainL10n.productBrand(context, product)} • ${l10n.expiryLabel}: ${product.expiryInfo?.expiryDate != null ? JCDomainL10n.localizedShortDate(context, product.expiryInfo!.expiryDate!) : l10n.checkPackLabel}',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          JCDisclaimerBanner(
            isWarning: true,
            shortTitle: l10n.cosmeticBannerShort,
            text: l10n.cosmeticDisclaimerFull,
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralSection(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required bool reduceMotion,
  }) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final n = product.nutrition;
    final serving = JCDomainL10n.servingSize(context, product);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JCRiskScoreCard(
          score: analysis.general.clarityScore,
          level: analysis.general.level,
          headline: JCDomainL10n.generalHeadline(context, analysis.general),
          summary: JCDomainL10n.generalSummary(context, analysis.general),
          subtitle: l10n.labelClarityIndex,
          reduceMotion: reduceMotion,
        ),
        if (analysis.general.findings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.base),
          AppCard(
            gradient: JCGradients.categoryTile(colors.brand, colors, isDark),
            borderColor: colors.brand.withValues(alpha: 0.22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: JCGradients.iconSphere(
                          colors.heroStart,
                          colors.heroEnd,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.listChecks,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Text(
                        l10n.keyTakeawaysTitle,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                for (final finding in analysis.general.findings)
                  _FindingTile(
                    finding: finding,
                    product: product,
                    ingredients: MockIngredients.resolve(product.ingredientIds),
                  ),
              ],
            ),
          ),
        ],
        if (n != null && n.hasAnyNutrition) ...[
          const SizedBox(height: AppSpacing.base),
          AppCard(
            gradient: JCGradients.healthBanner(colors, isDark),
            borderColor: colors.brand.withValues(alpha: 0.22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        gradient: JCGradients.iconSphere(
                          colors.heroStart,
                          colors.heroEnd,
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.flame,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.nutritionDashboard,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (serving != null)
                            Text(
                              '${l10n.servingContextPrefix}: $serving',
                              style: textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ResponsiveWrapGrid(
                  compactColumns: 2,
                  mediumColumns: 3,
                  expandedColumns: 3,
                  largeColumns: 3,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (n.caloriesPerServing != null)
                      NutritionCard(
                        label: l10n.nutritionCalories,
                        valueText:
                            '${n.caloriesPerServing!.round()} ${l10n.caloriesPerServingUnit}',
                        icon: LucideIcons.flame,
                        accentColor: colors.brand,
                      ),
                    if (n.carbsPerServingG != null)
                      NutritionCard(
                        label: l10n.nutritionCarbs,
                        valueText: '${n.carbsPerServingG} ${l10n.gramsUnit}',
                        icon: LucideIcons.wheat,
                        accentColor: colors.brandSecondary,
                      ),
                    if (n.sugarPerServingG != null || n.sugarPer100G != null)
                      NutritionCard(
                        label: l10n.nutritionSugar,
                        valueText:
                            '${n.sugarPerServingG ?? n.sugarPer100G} ${l10n.gramsUnit}',
                        subtitle: n.sugarPer100G != null
                            ? '${n.sugarPer100G}${l10n.gramsUnit} / 100${l10n.gramsUnit}'
                            : null,
                        progress:
                            (n.sugarPer100G ?? n.sugarPerServingG ?? 0) / 50,
                        icon: LucideIcons.candy,
                        accentColor: colors.caution,
                      ),
                    if (n.proteinPerServingG != null)
                      NutritionCard(
                        label: l10n.nutritionProtein,
                        valueText: '${n.proteinPerServingG} ${l10n.gramsUnit}',
                        icon: LucideIcons.dumbbell,
                        accentColor: colors.safe,
                      ),
                    if (n.totalFatPerServingG != null)
                      NutritionCard(
                        label: l10n.nutritionFat,
                        valueText: '${n.totalFatPerServingG} ${l10n.gramsUnit}',
                        icon: LucideIcons.droplet,
                        accentColor: colors.info,
                      ),
                    if (n.saturatedFatPerServingG != null)
                      NutritionCard(
                        label: l10n.saturatedFatShort,
                        valueText:
                            '${n.saturatedFatPerServingG} ${l10n.gramsUnit}',
                        progress:
                            (n.saturatedFatPer100G ??
                                n.saturatedFatPerServingG ??
                                0) /
                            20,
                        icon: LucideIcons.shieldAlert,
                        accentColor: colors.caution,
                      ),
                    if (n.sodiumPerServingMg != null)
                      NutritionCard(
                        label: l10n.nutritionSalt,
                        valueText:
                            '${n.sodiumPerServingMg!.round()} ${l10n.mgUnit}',
                        progress: (n.sodiumPerServingMg ?? 0) / 1000,
                        icon: LucideIcons.droplets,
                        accentColor: colors.highConcern,
                      ),
                    if (n.fiberPerServingG != null)
                      NutritionCard(
                        label: l10n.nutritionFibre,
                        valueText: '${n.fiberPerServingG} ${l10n.gramsUnit}',
                        icon: LucideIcons.leaf,
                        accentColor: colors.safe,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (analysis.nutritionInterpretation != null &&
                    analysis.nutritionInterpretation!.isNotEmpty) ...[
                  Text(
                    analysis.nutritionInterpretation!,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                ],
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    l10n.detailsToggle,
                    style: textTheme.labelLarge?.copyWith(color: colors.brand),
                  ),
                  children: [
                    _buildNutritionChart(context, n, colors, textTheme),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNutritionChart(
    BuildContext context,
    NutritionFacts n,
    JCColorTokens colors,
    TextTheme textTheme,
  ) {
    final l10n = context.l10n;
    final sugarVal = (n.sugarPer100G ?? n.sugarPerServingG ?? 0).clamp(0, 60);
    final fatVal = (n.totalFatPer100G ?? n.totalFatPerServingG ?? 0).clamp(
      0,
      60,
    );
    final satFatVal = (n.saturatedFatPer100G ?? n.saturatedFatPerServingG ?? 0)
        .clamp(0, 60);
    final sodiumScaled = ((n.sodiumPer100Mg ?? n.sodiumPerServingMg ?? 0) / 25)
        .clamp(0, 60);

    return SizedBox(
      height: 145,
      child: BarChart(
        BarChartData(
          maxY: 60,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 20,
            getDrawingHorizontalLine: (v) =>
                FlLine(color: colors.divider, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 20,
                getTitlesWidget: (val, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(
                    val.toInt().toString(),
                    style: textTheme.labelSmall,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (val, meta) {
                  final labels = [
                    l10n.chartSugar,
                    l10n.chartFat,
                    l10n.chartSatFat,
                    l10n.chartSalt,
                  ];
                  final idx = val.toInt();
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      idx >= 0 && idx < labels.length ? labels[idx] : '',
                      style: textTheme.labelSmall,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            _bar(0, sugarVal.toDouble(), colors.highConcern),
            _bar(1, fatVal.toDouble(), colors.info),
            _bar(2, satFatVal.toDouble(), colors.caution),
            _bar(3, sodiumScaled.toDouble(), colors.brand),
          ],
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 22,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
        ),
      ],
    );
  }

  Widget _buildPersonalizedSection(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
  }) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final p = analysis.personalized;
    final profile = context.read<HealthProfileBloc>().state.profile;
    final translatedAllergens = p.matchedAllergens
        .map((a) => JCDomainL10n.allergen(context, a))
        .join(', ');
    final pFg = p.level.foreground(colors);
    final pBg = p.level.background(colors);

    return AppCard(
      gradient: JCGradients.statusWash(pFg, pBg, colors, isDark),
      borderColor: p.hasAlerts
          ? pFg.withValues(alpha: 0.42)
          : colors.brand.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    pFg,
                    Color.lerp(pFg, Colors.black, 0.16)!,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  p.hasAlerts
                      ? LucideIcons.shieldAlert
                      : LucideIcons.heartHandshake,
                  size: 19,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Text(
                  l10n.personalizedHealthAnalysisTitle,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/profile/health'),
                child: Text(l10n.editProfile),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.whyAttention,
            style: textTheme.labelMedium?.copyWith(color: colors.brand),
          ),
          const SizedBox(height: 6),
          JCRiskBadge(
            level: p.level,
            customLabel: p.hasAlerts
                ? l10n.checkPersonalNotes
                : l10n.alignedWithProfile,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            JCDomainL10n.personalizedSummary(context, p, profile),
            style: textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
          ),
          if (p.matchedAllergens.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.criticalContainer,
                borderRadius: AppRadius.mdAll,
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.octagonAlert,
                    color: colors.critical,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      '${l10n.allergenMatchPrefix}: $translatedAllergens',
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.critical,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (p.findings.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            for (final finding in p.findings)
              _FindingTile(
                finding: finding,
                product: product,
                ingredients: MockIngredients.resolve(product.ingredientIds),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildIngredientsSection(
    BuildContext context, {
    required Product product,
    required List<IngredientInfo> ingredients,
    required List<String> matchedAllergens,
  }) {
    final l10n = context.l10n;
    final matchedLower = matchedAllergens.map((e) => e.toLowerCase()).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: l10n.ingredientIntelligenceTitle,
          subtitle: l10n.tapIngredientDetails,
          actionLabel: l10n.explorerActionLabel,
          onAction: () => context.push('/ingredients'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (ingredients.isEmpty)
          AppCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final raw in product.rawIngredientLabels)
                  ActionChip(
                    label: Text(raw),
                    onPressed: () => context.push('/ingredients'),
                  ),
              ],
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < ingredients.length; i++) ...[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    JCIngredientCard(
                      ingredient: ingredients[i],
                      isAllergenMatch: ingredients[i].allergenTags.any(
                        (tag) => matchedLower.contains(tag.toLowerCase()),
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.push('/ingredients/${ingredients[i].id}'),
                      child: Text(l10n.fullIngredientProfileLink),
                    ),
                  ],
                ),
                if (i < ingredients.length - 1)
                  const SizedBox(height: AppSpacing.xs),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildAiRecommendationsSection(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final questions = analysis.questionsForProfessional.isNotEmpty
        ? analysis.questionsForProfessional
        : JCDomainL10n.recommendationQuestions(
            context,
            product,
            analysis,
          );

    return AppCard(
      gradient: JCGradients.healthBanner(colors, isDark),
      borderColor: colors.brand.withValues(alpha: 0.28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.heroStart,
                    colors.heroEnd,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  LucideIcons.lightbulb,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.aiRecommendations,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (analysis.aiProviderUsed != null &&
                  analysis.aiProviderUsed!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.brandSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    analysis.aiProviderUsed!.toUpperCase(),
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.brand,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ExpansionTile(
            initiallyExpanded: analysis.suggestedActions.isNotEmpty ||
                (analysis.nutritionInterpretation?.isNotEmpty ?? false),
            tilePadding: EdgeInsets.zero,
            title: Text(
              l10n.detailsToggle,
              style: textTheme.labelLarge?.copyWith(color: colors.brand),
            ),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    JCDomainL10n.generalSummary(context, analysis.general),
                    style: textTheme.bodyMedium,
                  ),
                  if (analysis.suggestedActions.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    for (final action in analysis.suggestedActions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '✓ $action',
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.primaryText,
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  for (final q in questions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $q', style: textTheme.bodySmall),
                    ),
                  if (analysis.evidenceReferences.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${l10n.sourcePrefix}: ${analysis.evidenceReferences.join(', ')}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.secondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactReliabilityStrip(
    BuildContext context, {
    required Product product,
    required ProductAnalysisResult analysis,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final reg = analysis.regulatory;
    final isRecall = reg.status == RegulatoryStatusType.simulatedRecall;
    final missing = JCDomainL10n.productMissing(context, product);

    return AppCard(
      onTap: () => showJCBottomSheet<void>(
        context,
        title: l10n.dataSourceVerificationTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.recallCheckPrefix}: ${JCDomainL10n.regulatoryStatus(context, reg.status)}',
              style: textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              JCDomainL10n.regulatoryNote(context, reg),
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${l10n.sourcePrefix}: ${JCDomainL10n.dataSource(context, product)}',
              style: textTheme.bodySmall,
            ),
            Text(
              '${l10n.confidencePrefix}: ${(product.ocrConfidence * 100).round()}% • ${l10n.updatedPrefix} ${JCDomainL10n.localizedShortDate(context, product.lastUpdated)}',
              style: textTheme.bodySmall,
            ),
            if (missing.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${l10n.missingPrefix}: ${missing.join(', ')}',
                style: textTheme.bodySmall?.copyWith(color: colors.caution),
              ),
            ],
          ],
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.md,
      ),
      borderColor: isRecall ? colors.critical.withValues(alpha: 0.45) : null,
      child: Row(
        children: [
          Icon(
            isRecall ? LucideIcons.octagonAlert : LucideIcons.database,
            size: 18,
            color: isRecall ? colors.critical : colors.brand,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRecall
                      ? '${l10n.demoBatchRecallPrefix}: ${reg.affectedBatch ?? ''}'
                      : '${JCDomainL10n.verificationLabel(context, product.verificationStatus)} • ${(product.ocrConfidence * 100).round()}% ${l10n.confidenceWord}',
                  style: textTheme.labelLarge,
                ),
                Text(l10n.tapForSourceRecall, style: textTheme.labelSmall),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 16, color: colors.secondaryText),
        ],
      ),
    );
  }
}

class _FindingTile extends StatefulWidget {
  const _FindingTile({
    required this.finding,
    required this.product,
    required this.ingredients,
  });

  final RuleTriggerFinding finding;
  final Product product;
  final List<IngredientInfo> ingredients;

  @override
  State<_FindingTile> createState() => _FindingTileState();
}

class _FindingTileState extends State<_FindingTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = widget.finding.level.foreground(colors);
    final bg = widget.finding.level.background(colors);
    final textTheme = Theme.of(context).textTheme;
    final title = JCDomainL10n.findingTitle(
      context,
      widget.finding,
      product: widget.product,
      ingredients: widget.ingredients,
    );
    final explanation = JCDomainL10n.findingExplanation(
      context,
      widget.finding,
      product: widget.product,
      ingredients: widget.ingredients,
    );
    final fact = JCDomainL10n.findingSupportingFact(
      context,
      widget.finding,
      product: widget.product,
      ingredients: widget.ingredients,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          decoration: BoxDecoration(
            color: _expanded
                ? bg.withValues(alpha: isDark ? 0.36 : 0.65)
                : (isDark ? colors.elevatedSurface : Colors.white),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: _expanded ? fg.withValues(alpha: 0.35) : colors.divider,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: fg,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    JCDomainL10n.safetyShort(context, widget.finding.level),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 16,
                    color: colors.secondaryText,
                  ),
                ],
              ),
              if (_expanded) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  explanation,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.primaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fact,
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

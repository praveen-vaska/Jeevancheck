import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../generated/l10n/app_localizations.dart';
import '../bloc/onboarding_cubit.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.index,
    required this.tag,
    required this.headline,
    required this.description,
    required this.accent,
  });

  final int index;
  final String tag;
  final String headline;
  final String description;
  final Color accent;
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AnimationConfig.reduceMotion(context)) {
      _ambientController.stop();
    } else if (!_ambientController.isAnimating) {
      _ambientController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  List<_OnboardingSlideData> _slides(
    BuildContext context,
    JCColorTokens colors,
  ) {
    final l10n = context.l10n;
    return [
      _OnboardingSlideData(
        index: 0,
        tag: l10n.onboardingTag1,
        headline: l10n.onboardingTitle1,
        description: l10n.onboardingDesc1,
        accent: colors.brand,
      ),
      _OnboardingSlideData(
        index: 1,
        tag: l10n.onboardingTag2,
        headline: l10n.onboardingTitle2,
        description: l10n.onboardingDesc2,
        accent: colors.brandSecondary,
      ),
      _OnboardingSlideData(
        index: 2,
        tag: l10n.onboardingTag3,
        headline: l10n.onboardingTitle3,
        description: l10n.onboardingDesc3,
        accent: colors.heroEnd,
      ),
      _OnboardingSlideData(
        index: 3,
        tag: l10n.onboardingTag4,
        headline: l10n.onboardingTitle4,
        description: l10n.onboardingDesc4,
        accent: colors.heroStart,
      ),
    ];
  }

  Future<void> _goToRoute(String route) async {
    await context.read<OnboardingCubit>().completeOnboarding();
    if (!mounted) return;
    context.go(route);
  }

  void _next(int current, int total) {
    if (current >= total - 1) {
      _goToRoute('/register');
      return;
    }
    _pageController.animateToPage(
      current + 1,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  void _previous(int current) {
    if (current <= 0) return;
    _pageController.animateToPage(
      current - 1,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final slides = _slides(context, colors);
    final reduced = AnimationConfig.reduceMotion(context);

    return Scaffold(
      body: BlocSelector<OnboardingCubit, OnboardingState, int>(
        selector: (state) => state.currentPage,
        builder: (context, activeIdxRaw) {
          final activeIdx = activeIdxRaw.clamp(0, slides.length - 1);
          final slideAccent = slides[activeIdx].accent;

          return JCAmbientAuroraBackdrop(
            primaryGlow: slideAccent,
            secondaryGlow: Color.lerp(slideAccent, colors.accentTeal, 0.5)!,
            tertiaryGlow: Color.lerp(slideAccent, colors.heroEnd, 0.5)!,
            animate: !reduced,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 940),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.base,
                          vertical: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    slideAccent,
                                    Color.lerp(slideAccent, Colors.white, 0.28)!,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                LucideIcons.shieldCheck,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                l10n.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleMedium,
                              ),
                            ),
                            const JCLanguageSwitchPill(compact: true),
                            if (activeIdx < slides.length - 1)
                              TextButton(
                                onPressed: () => _goToRoute('/login'),
                                child: Text(l10n.skip),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          itemCount: slides.length,
                          onPageChanged: (index) =>
                              context.read<OnboardingCubit>().setPage(index),
                          itemBuilder: (context, index) {
                            final slide = slides[index];
                            return _OnboardingSlideView(
                              slide: slide,
                              pageController: _pageController,
                              ambientController: _ambientController,
                              reduced: reduced,
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          AppSpacing.sm,
                          AppSpacing.lg,
                          AppSpacing.lg,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.base),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.94),
                            borderRadius: AppRadius.heroAll,
                            border: Border.all(
                              color: slideAccent.withValues(alpha: 0.24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: slideAccent.withValues(alpha: 0.10),
                                blurRadius: 22,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: activeIdx == slides.length - 1
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Center(
                                      child: SmoothPageIndicator(
                                        controller: _pageController,
                                        count: slides.length,
                                        effect: ExpandingDotsEffect(
                                          dotHeight: 8,
                                          dotWidth: 8,
                                          expansionFactor: 3.4,
                                          spacing: 7,
                                          activeDotColor: slideAccent,
                                          dotColor: colors.divider,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.base),
                                    JCPrimaryButton(
                                      label: l10n.getStarted,
                                      icon: LucideIcons.arrowRight,
                                      expand: true,
                                      gradient: LinearGradient(
                                        colors: [
                                          colors.heroStart,
                                          colors.heroEnd,
                                        ],
                                      ),
                                      onPressed: () =>
                                          _goToRoute('/register'),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    JCSecondaryButton(
                                      label: l10n.alreadyHaveAccountLogin,
                                      icon: LucideIcons.logIn,
                                      expand: true,
                                      onPressed: () => _goToRoute('/login'),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    if (activeIdx > 0) ...[
                                      JCIconButton(
                                        icon: LucideIcons.chevronLeft,
                                        tooltip: l10n.back,
                                        onPressed: () => _previous(activeIdx),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                    ],
                                    SmoothPageIndicator(
                                      controller: _pageController,
                                      count: slides.length,
                                      effect: ExpandingDotsEffect(
                                        dotHeight: 8,
                                        dotWidth: 8,
                                        expansionFactor: 3.4,
                                        spacing: 6,
                                        activeDotColor: slideAccent,
                                        dotColor: colors.divider,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: JCPrimaryButton(
                                          label: l10n.next,
                                          icon: LucideIcons.chevronRight,
                                          gradient: LinearGradient(
                                            colors: [
                                              slideAccent,
                                              Color.lerp(
                                                slideAccent,
                                                colors.accentTeal,
                                                0.35,
                                              )!,
                                            ],
                                          ),
                                          onPressed: () =>
                                              _next(activeIdx, slides.length),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OnboardingSlideView extends StatelessWidget {
  const _OnboardingSlideView({
    required this.slide,
    required this.pageController,
    required this.ambientController,
    required this.reduced,
  });

  final _OnboardingSlideData slide;
  final PageController pageController;
  final AnimationController ambientController;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= Breakpoints.compactMax + 80;
        final compactHeight = constraints.maxHeight < 420;
        final sceneHeight = wide
            ? 290.0
            : compactHeight
            ? 152.0
            : (constraints.maxHeight * 0.44).clamp(168.0, 250.0);

        final sceneCard = RepaintBoundary(
          child: AnimatedBuilder(
            animation: pageController,
            builder: (context, child) {
              double delta = 0;
              if (pageController.hasClients &&
                  pageController.position.haveDimensions) {
                delta =
                    (pageController.page ?? slide.index.toDouble()) -
                    slide.index;
              }
              final absDelta = delta.abs().clamp(0.0, 1.0);
              final scale = reduced ? 1.0 : (1.0 - (absDelta * 0.1));
              final opacity = reduced ? 1.0 : (1.0 - (absDelta * 0.35));
              final parallaxX = reduced ? 0.0 : (delta * 34);

              return Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(parallaxX, absDelta * 10),
                  child: Transform.scale(scale: scale, child: child),
                ),
              );
            },
            child: _OnboardingSceneShowcase(
              index: slide.index,
              height: sceneHeight,
              accent: slide.accent,
              ambientController: ambientController,
              reduced: reduced,
            ),
          ),
        );

        final copyBlock = RepaintBoundary(
          child: AnimatedBuilder(
            animation: pageController,
            builder: (context, child) {
              double delta = 0;
              if (pageController.hasClients &&
                  pageController.position.haveDimensions) {
                delta =
                    (pageController.page ?? slide.index.toDouble()) -
                    slide.index;
              }
              final absDelta = delta.abs().clamp(0.0, 1.0);
              final opacity = reduced ? 1.0 : (1.0 - (absDelta * 0.55));
              final parallaxX = reduced ? 0.0 : (delta * -18);

              return Opacity(
                opacity: opacity,
                child: Transform.translate(
                  offset: Offset(parallaxX, 0),
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: wide
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: slide.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _tagIcon(slide.index),
                        size: 14,
                        color: slide.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        slide.tag,
                        style: textTheme.labelMedium?.copyWith(
                          color: slide.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  slide.headline,
                  textAlign: wide ? TextAlign.left : TextAlign.center,
                  style: compactHeight
                      ? textTheme.headlineMedium
                      : textTheme.headlineLarge,
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                Text(
                  slide.description,
                  textAlign: wide ? TextAlign.left : TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 16).clamp(0, double.infinity),
            ),
            child: wide
                ? Row(
                    children: [
                      Expanded(child: sceneCard),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(child: copyBlock),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      sceneCard,
                      SizedBox(
                        height: compactHeight ? AppSpacing.md : AppSpacing.lg,
                      ),
                      copyBlock,
                    ],
                  ),
          ),
        );
      },
    );
  }

  IconData _tagIcon(int index) {
    return switch (index) {
      0 => LucideIcons.scanBarcode,
      1 => LucideIcons.heartPulse,
      2 => LucideIcons.volume2,
      _ => LucideIcons.shieldCheck,
    };
  }
}

class _OnboardingSceneShowcase extends StatelessWidget {
  const _OnboardingSceneShowcase({
    required this.index,
    required this.height,
    required this.accent,
    required this.ambientController,
    required this.reduced,
  });

  final int index;
  final double height;
  final Color accent;
  final AnimationController ambientController;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final l10n = context.l10n;

    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.14),
            colors.surface,
            colors.brandSoft.withValues(alpha: 0.55),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: switch (index) {
        0 => _buildScanPackScene(colors, l10n),
        1 => _buildHealthTrafficScene(colors, l10n),
        2 => _buildVoiceWaveScene(colors, l10n),
        _ => _buildReadyShieldScene(colors, l10n),
      },
    );
  }

  Widget _buildScanPackScene(JCColorTokens colors, AppLocalizations l10n) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Floating corner category badges
        Align(
          alignment: Alignment.topLeft,
          child: _MiniPill(
            icon: LucideIcons.utensils,
            label: l10n.scanFood,
            color: colors.brand,
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: _MiniPill(
            icon: LucideIcons.pill,
            label: l10n.scanMedicine,
            color: colors.info,
          ),
        ),
        // Central product card with sweeping laser scanner beam
        Container(
          width: 146,
          height: height * 0.68,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.brand.withValues(alpha: 0.35), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: colors.brand.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colors.brandSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      LucideIcons.packageCheck,
                      size: 26,
                      color: colors.brand,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final w in [3.0, 5.0, 2.0, 6.0, 3.0, 4.0, 2.0])
                        Container(
                          width: w,
                          height: 16,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          color: colors.primaryText.withValues(alpha: 0.7),
                        ),
                    ],
                  ),
                ],
              ),
              if (!reduced)
                AnimatedBuilder(
                  animation: ambientController,
                  builder: (context, _) {
                    final y = -0.68 + (ambientController.value * 1.36);
                    return Align(
                      alignment: Alignment(0, y),
                      child: Container(
                        height: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              colors.brand,
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.brand.withValues(alpha: 0.45),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthTrafficScene(JCColorTokens colors, AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: ambientController,
          builder: (context, child) {
            final scale = reduced
                ? 1.0
                : 1.0 + (math.sin(ambientController.value * math.pi) * 0.06);
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.heroStart, colors.heroEnd],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: colors.brand.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              LucideIcons.heartPulse,
              color: Colors.white,
              size: 34,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.base),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TrafficRowCard(
                color: colors.safe,
                bg: colors.safeContainer,
                icon: LucideIcons.shieldCheck,
                text: l10n.conditionDiabetes,
              ),
              const SizedBox(height: 8),
              _TrafficRowCard(
                color: colors.caution,
                bg: colors.cautionContainer,
                icon: LucideIcons.triangleAlert,
                text: l10n.nutritionSugar,
              ),
              const SizedBox(height: 8),
              _TrafficRowCard(
                color: colors.critical,
                bg: colors.criticalContainer,
                icon: LucideIcons.octagonAlert,
                text: l10n.allergyLabel,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVoiceWaveScene(JCColorTokens colors, AppLocalizations l10n) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.brand.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: colors.brand.withValues(alpha: 0.1),
                blurRadius: 16,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.brand,
                child: const Icon(
                  LucideIcons.volume2,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              AnimatedBuilder(
                animation: ambientController,
                builder: (context, _) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (int i = 0; i < 7; i++)
                        Builder(
                          builder: (context) {
                            final phase =
                                (ambientController.value * math.pi * 2) +
                                (i * 0.7);
                            final h = reduced
                                ? (14.0 + (i % 3) * 8.0)
                                : (10.0 + ((math.sin(phase) + 1) * 0.5) * 24.0);
                            return Container(
                              width: 5,
                              height: h,
                              margin: const EdgeInsets.symmetric(horizontal: 2.5),
                              decoration: BoxDecoration(
                                color: i.isEven
                                    ? colors.brand
                                    : colors.brandSecondary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            _MiniPill(
              icon: LucideIcons.languages,
              label: 'తెలుగు · हिन्दी · EN',
              color: colors.brand,
            ),
            _MiniPill(
              icon: LucideIcons.headphones,
              label: l10n.listenToAnalysis,
              color: colors.safe,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildReadyShieldScene(JCColorTokens colors, AppLocalizations l10n) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (!reduced)
          AnimatedBuilder(
            animation: ambientController,
            builder: (context, _) {
              final v = ambientController.value;
              return Container(
                width: 112 + (v * 26),
                height: 112 + (v * 26),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.brand.withValues(alpha: (1 - v) * 0.35),
                    width: 2,
                  ),
                ),
              );
            },
          ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [colors.brandDeep, colors.brand, colors.accentTeal],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: colors.brand.withValues(alpha: 0.28),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.shieldCheck,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _MiniPill(
                  icon: LucideIcons.scanLine,
                  label: l10n.navScan,
                  color: colors.brand,
                ),
                _MiniPill(
                  icon: LucideIcons.lock,
                  label: l10n.privacyDataLabel,
                  color: colors.safe,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrafficRowCard extends StatelessWidget {
  const _TrafficRowCard({
    required this.color,
    required this.bg,
    required this.icon,
    required this.text,
  });

  final Color color;
  final Color bg;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

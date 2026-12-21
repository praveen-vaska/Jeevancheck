import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../bloc/onboarding_cubit.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.autoNavigateDelay = AnimationConfig.splash,
  });

  final Duration autoNavigateDelay;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _logoScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.62, curve: Curves.easeOutCubic),
      ),
    );
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.50, curve: Curves.easeOut),
    );
    _titleFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.24, 0.78, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.24, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _footerFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();
    _bootstrap();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AnimationConfig.reduceMotion(context)) {
      _controller.value = 1;
    }
  }

  Future<void> _bootstrap() async {
    final onboardingCubit = context.read<OnboardingCubit>();
    final authBloc = context.read<AuthBloc>();

    final authReady =
        (authBloc.state.status != AuthStatus.initial &&
            authBloc.state.status != AuthStatus.loading)
        ? Future<void>.value()
        : authBloc.stream
              .firstWhere(
                (s) =>
                    s.status != AuthStatus.initial &&
                    s.status != AuthStatus.loading,
              )
              .timeout(
                const Duration(seconds: 2),
                onTimeout: () => authBloc.state,
              );

    if (authBloc.state.status == AuthStatus.initial) {
      authBloc.add(const AuthSessionChecked());
    }

    await Future.wait([
      onboardingCubit.checkStatus(),
      authReady,
      Future<void>.delayed(widget.autoNavigateDelay),
    ]);

    if (!mounted) return;
    if (!onboardingCubit.state.isCompleted) {
      context.go('/onboarding');
      return;
    }
    if (authBloc.state.isAuthenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: JCAmbientAuroraBackdrop(
        primaryGlow: colors.brand,
        secondaryGlow: colors.accentTeal,
        tertiaryGlow: colors.brandSecondary,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Spacer(),
                RepaintBoundary(
                  child: FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.45),
                          border: Border.all(
                            color: colors.accentTeal.withValues(alpha: 0.25),
                            width: 1.5,
                          ),
                        ),
                        child: JCShimmerSheen(
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.heroStart,
                                  colors.brand,
                                  colors.heroEnd,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: [
                                BoxShadow(
                                  color: colors.brand.withValues(alpha: 0.34),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),
                            child: const Icon(
                              LucideIcons.shieldCheck,
                              color: Colors.white,
                              size: 46,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FadeTransition(
                  opacity: _titleFade,
                  child: SlideTransition(
                    position: _titleSlide,
                    child: Column(
                      children: [
                        Text(
                          AppConstants.appName,
                          style: textTheme.displaySmall?.copyWith(
                            color: colors.primaryText,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.l10n.tagline,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.secondaryText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _footerFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 96,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            minHeight: 3,
                            backgroundColor: colors.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.brand,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'v${AppConstants.appVersion}',
                        style: textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

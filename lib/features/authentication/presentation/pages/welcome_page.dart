import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/animations/animation_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_illustrations.dart';
import '../bloc/auth_bloc.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          context.go('/home');
        }
      },
      child: Scaffold(
        body: JCAmbientAuroraBackdrop(
          primaryGlow: colors.brand,
          secondaryGlow: colors.accentTeal,
          tertiaryGlow: colors.brandSecondary,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: context.adaptivePagePadding,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCard(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        gradient: JCGradients.homeSpotlightCard(
                          colors,
                          Theme.of(context).brightness == Brightness.dark,
                        ),
                        borderColor: colors.accentTeal.withValues(alpha: 0.25),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    colors.heroStart,
                                    colors.heroEnd,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.brand.withValues(alpha: 0.28),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const JCIllustration(
                                type: JCIllustrationType.brandLogo,
                                size: 76,
                                animate: true,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Welcome to ${AppConstants.appName}',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            AppConstants.tagline,
                            textAlign: TextAlign.center,
                            style: textTheme.titleMedium?.copyWith(
                              color: colors.brand,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Simple ingredient checks, personal health alerts, and expiry tracking.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          JCPrimaryButton(
                            label: 'Login',
                            icon: LucideIcons.logIn,
                            expand: true,
                            onPressed: () => context.push('/login'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          JCSecondaryButton(
                            label: 'Create Account',
                            icon: LucideIcons.userPlus,
                            expand: true,
                            onPressed: () => context.push('/register'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton.icon(
                            onPressed: () {
                              context.read<AuthBloc>().add(
                                const AuthGuestModeRequested(),
                              );
                            },
                            icon: const Icon(LucideIcons.compass, size: 18),
                            label: const Text('Continue as Guest'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    const JCDisclaimerBanner(
                      shortTitle: 'Demo app with sample data — tap for details',
                      text: AppConstants.demoDataNotice,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

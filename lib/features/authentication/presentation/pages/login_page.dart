import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_illustrations.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
          AuthLoginRequested(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  void _showLegalSheet(BuildContext context, {required bool isPrivacy}) {
    showJCBottomSheet<void>(
      context,
      title: isPrivacy ? 'Privacy Policy' : 'Terms of Service',
      child: Text(
        isPrivacy
            ? 'JeevanCheck stores your optional health preferences only with your consent to personalize product label explanations. You can edit or delete your health profile and account data at any time in Profile & Settings. Extracted label text is processed securely and never sold to third parties.'
            : 'JeevanCheck provides informational, profile-relative product insights from package labels and AI explanations. It does not make medical claims, diagnose conditions, or replace qualified healthcare professionals. Always verify allergen and medicine details on the physical packaging.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          final target = widget.redirectTo;
          if (target != null && target.isNotEmpty && target.startsWith('/')) {
            context.go(target);
          } else {
            context.go('/home');
          }
        } else if (state.status == AuthStatus.failure &&
            state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state.status == AuthStatus.loading;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          body: JCAmbientAuroraBackdrop(
            primaryGlow: colors.brand,
            secondaryGlow: colors.accentTeal,
            tertiaryGlow: colors.brandSecondary,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: context.adaptivePagePadding,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Breakpoints.formMaxWidth,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const JCIllustration(
                                type: JCIllustrationType.brandLogo,
                                size: 48,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppConstants.appName,
                                      style: textTheme.titleLarge,
                                    ),
                                    Text(
                                      l10n.tagline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colors.brand,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const JCLanguageSwitchPill(compact: true),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: colors.subtleSurface,
                              borderRadius: AppRadius.lgAll,
                              border: Border.all(color: colors.divider),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: JCGradients.ctaPrimary(
                                        colors,
                                        isDark,
                                      ),
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      l10n.loginTitle,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              Expanded(
                                child: InkWell(
                                  borderRadius: AppRadius.mdAll,
                                  onTap: () => context.go('/register'),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    child: Center(
                                      child: Text(
                                        l10n.registerTitle,
                                        style: textTheme.labelLarge?.copyWith(
                                          color: colors.secondaryText,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(l10n.welcomeBack, style: textTheme.headlineLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.signInSubtext,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          controller: _emailController,
                          label: l10n.emailLabel,
                          hintText: 'you@example.com',
                          prefixIcon: LucideIcons.mail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (val) {
                            if (val == null || !val.contains('@')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.base),
                        AppTextField(
                          controller: _passwordController,
                          label: l10n.passwordLabel,
                          hintText: 'Minimum 6 characters',
                          prefixIcon: LucideIcons.lock,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              _obscurePassword
                                  ? LucideIcons.eye
                                  : LucideIcons.eyeOff,
                              size: 18,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                          validator: (val) {
                            if (val == null || val.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: isLoading
                                ? null
                                : () => context.push('/forgot-password'),
                            child: Text(l10n.forgotPasswordCta),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        JCPrimaryButton(
                          label: l10n.loginButton,
                          icon: LucideIcons.logIn,
                          expand: true,
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(child: Divider(color: colors.divider)),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                              ),
                              child: Text('OR', style: textTheme.labelSmall),
                            ),
                            Expanded(child: Divider(color: colors.divider)),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        JCSecondaryButton(
                          label: l10n.continueWithGoogle,
                          icon: LucideIcons.globe,
                          expand: true,
                          onPressed: isLoading
                              ? null
                              : () => context.read<AuthBloc>().add(
                                    const AuthGoogleSignInRequested(),
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton.icon(
                          onPressed: isLoading
                              ? null
                              : () => context.read<AuthBloc>().add(
                                    const AuthGuestModeRequested(),
                                  ),
                          icon: const Icon(LucideIcons.compass, size: 17),
                          label: Text(l10n.continueAsGuest),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'New to JeevanCheck?',
                              style: textTheme.bodyMedium,
                            ),
                            TextButton(
                              onPressed: () => context.go('/register'),
                              child: Text(l10n.registerTitle),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _showLegalSheet(context, isPrivacy: false),
                              child: const Text('Terms of Service'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _showLegalSheet(context, isPrivacy: true),
                              child: const Text('Privacy Policy'),
                            ),
                          ],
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
      },
    );
  }
}

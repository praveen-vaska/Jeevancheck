import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_inputs.dart';
import '../bloc/auth_bloc.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  int _resendCount = 0;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _send({bool isResend = false}) {
    if (!isResend && !(_formKey.currentState?.validate() ?? false)) return;
    final targetEmail = _emailController.text.trim();
    if (targetEmail.isEmpty) return;
    if (isResend) {
      setState(() => _resendCount++);
    }
    context.read<AuthBloc>().add(AuthForgotPasswordSubmitted(targetEmail));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.failure && state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      builder: (context, state) {
        final sent = state.status == AuthStatus.passwordResetSent;
        final isLoading = state.status == AuthStatus.loading;

        return Scaffold(
          appBar: JCCustomAppBar(title: l10n.forgotPasswordTitle),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: context.adaptivePagePadding,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Breakpoints.formMaxWidth,
                  ),
                  child: sent
                      ? AppCard(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: colors.safeContainer,
                                child: Icon(
                                  LucideIcons.mailCheck,
                                  color: colors.safe,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.base),
                              Text(
                                'Check Your Email',
                                textAlign: TextAlign.center,
                                style: textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'We sent password reset instructions to ${state.pendingEmail ?? _emailController.text.trim()}.',
                                textAlign: TextAlign.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.secondaryText,
                                ),
                              ),
                              if (_resendCount > 0) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Reset email re-sent ($_resendCount).',
                                  textAlign: TextAlign.center,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.safe,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              JCPrimaryButton(
                                label: 'Back to Login',
                                icon: LucideIcons.arrowLeft,
                                expand: true,
                                onPressed: () => context.go('/login'),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              JCSecondaryButton(
                                label: l10n.resendResetLink,
                                icon: LucideIcons.refreshCw,
                                expand: true,
                                onPressed: isLoading
                                    ? null
                                    : () => _send(isResend: true),
                              ),
                            ],
                          ),
                        )
                      : Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Reset Your Password',
                                style: textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Enter the email linked to your JeevanCheck account and we will send a password reset link.',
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
                                onSubmitted: (_) => _send(),
                                validator: (v) => v == null || !v.contains('@')
                                    ? 'Enter a valid email address'
                                    : null,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              JCPrimaryButton(
                                label: l10n.sendResetLink,
                                icon: LucideIcons.send,
                                expand: true,
                                isLoading: isLoading,
                                onPressed: _send,
                              ),
                            ],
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

class OtpVerificationPage extends StatefulWidget {
  const OtpVerificationPage({super.key});

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final _otpController = TextEditingController(text: '123456');

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          context.go('/health-profile?setup=true');
        } else if (state.status == AuthStatus.failure &&
            state.message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: const JCCustomAppBar(title: 'Verify Code'),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: context.adaptivePagePadding,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Breakpoints.formMaxWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Verification Code', style: textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Enter the 6-digit verification code for ${state.pendingEmail ?? 'your account'}.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppTextField(
                        controller: _otpController,
                        label: '6-Digit Code',
                        hintText: '123456',
                        prefixIcon: LucideIcons.shieldCheck,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      JCPrimaryButton(
                        label: 'Verify & Continue',
                        icon: LucideIcons.circleCheck,
                        expand: true,
                        isLoading: state.status == AuthStatus.loading,
                        onPressed: () {
                          context.read<AuthBloc>().add(
                                AuthOtpVerified(_otpController.text.trim()),
                              );
                        },
                      ),
                    ],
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

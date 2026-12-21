import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../bloc/auth_bloc.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _showTermsError = false;
  String _passwordValue = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  _PasswordStrength _evaluateStrength(String password) {
    if (password.isEmpty) {
      return const _PasswordStrength(0, 'Enter a password', 0.0);
    }
    var score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (RegExp(r'[A-Z]').hasMatch(password) &&
        RegExp(r'[a-z]').hasMatch(password)) {
      score++;
    }
    if (RegExp(r'[0-9!@#\$%^&*(),.?":{}|<>]').hasMatch(password)) {
      score++;
    }
    return switch (score) {
      <= 1 => const _PasswordStrength(1, 'Weak', 0.25),
      2 => const _PasswordStrength(2, 'Fair', 0.5),
      3 => const _PasswordStrength(3, 'Good', 0.78),
      _ => const _PasswordStrength(4, 'Strong', 1.0),
    };
  }

  void _submit() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
    }
    if (!valid || !_acceptedTerms) return;

    context.read<AuthBloc>().add(
      AuthRegisterRequested(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final strength = _evaluateStrength(_passwordValue);

    final strengthColor = switch (strength.level) {
      1 => colors.critical,
      2 => colors.caution,
      3 => colors.brandSecondary,
      4 => colors.safe,
      _ => colors.divider,
    };

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.isAuthenticated) {
          if (state.isNewRegistration) {
            context.go('/health-profile?setup=true');
          } else {
            context.go('/home');
          }
        } else if (state.status == AuthStatus.failure &&
            state.message != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: JCCustomAppBar(
            title: l10n.registerTitle,
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: AppSpacing.sm),
                child: Center(child: JCLanguageSwitchPill(compact: true)),
              ),
            ],
          ),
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
                                  child: InkWell(
                                    borderRadius: AppRadius.mdAll,
                                    onTap: () => context.go('/login'),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Center(
                                        child: Text(
                                          l10n.loginTitle,
                                          style: textTheme.labelLarge?.copyWith(
                                            color: colors.secondaryText,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: JCGradients.ctaPrimary(
                                        colors,
                                        Theme.of(context).brightness ==
                                            Brightness.dark,
                                      ),
                                      borderRadius: AppRadius.mdAll,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      l10n.registerTitle,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            l10n.signUpSubtext,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AppTextField(
                            controller: _nameController,
                            label: l10n.fullNameLabel,
                            hintText: 'e.g. Praveen Kumar',
                            prefixIcon: LucideIcons.user,
                            textInputAction: TextInputAction.next,
                            validator: (v) => v == null || v.trim().length < 2
                                ? 'Enter your full name'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.base),
                          AppTextField(
                            controller: _emailController,
                            label: l10n.emailLabel,
                            hintText: 'you@example.com',
                            prefixIcon: LucideIcons.mail,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (v) => v == null || !v.contains('@')
                                ? 'Enter a valid email address'
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.base),
                          AppTextField(
                            controller: _passwordController,
                            label: l10n.passwordLabel,
                            hintText: 'Minimum 6 characters',
                            prefixIcon: LucideIcons.lock,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            onChanged: (val) =>
                                setState(() => _passwordValue = val),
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
                            validator: (v) => v == null || v.length < 6
                                ? 'Password must be at least 6 characters'
                                : null,
                          ),
                          if (_passwordValue.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: strength.progress,
                                      minHeight: 6,
                                      backgroundColor: colors.subtleSurface,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        strengthColor,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  strength.label,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: strengthColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.base),
                          AppTextField(
                            controller: _confirmPasswordController,
                            label: l10n.confirmPasswordLabel,
                            hintText: 'Re-enter your password',
                            prefixIcon: LucideIcons.shieldCheck,
                            obscureText: _obscureConfirm,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            suffixIcon: IconButton(
                              tooltip: _obscureConfirm
                                  ? 'Show confirm password'
                                  : 'Hide confirm password',
                              icon: Icon(
                                _obscureConfirm
                                    ? LucideIcons.eye
                                    : LucideIcons.eyeOff,
                                size: 18,
                              ),
                              onPressed: () {
                                setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                );
                              },
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Confirm your password';
                              }
                              if (v != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: _acceptedTerms,
                            title: Text(
                              l10n.termsAgreement,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.primaryText,
                              ),
                            ),
                            onChanged: (val) => setState(() {
                              _acceptedTerms = val ?? false;
                              if (_acceptedTerms) _showTermsError = false;
                            }),
                          ),
                          if (_showTermsError)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: Text(
                                'Please accept the Terms and Privacy Policy to continue.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.critical,
                                ),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          JCPrimaryButton(
                            label: l10n.registerButton,
                            icon: LucideIcons.userPlus,
                            expand: true,
                            isLoading: state.status == AuthStatus.loading,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Already have an account?',
                                style: textTheme.bodyMedium,
                              ),
                              TextButton(
                                onPressed: () => context.go('/login'),
                                child: Text(l10n.loginButton),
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

class _PasswordStrength {
  const _PasswordStrength(this.level, this.label, this.progress);

  final int level;
  final String label;
  final double progress;
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/config/app_env.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/platform_capabilities_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../../../onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../domain/settings_repository.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/theme_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _showBackendConfigSheet(
    BuildContext context,
    AppSettings current,
  ) async {
    await showJCBottomSheet<void>(
      context,
      title: context.l10n.backendAiTitle,
      child: _BackendConfigSheetBody(initialSettings: current),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final themeMode = context.watch<ThemeCubit>().state;
    final l10n = context.l10n;
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listenWhen: (prev, curr) =>
            curr.statusMessage != null &&
            prev.statusMessage != curr.statusMessage,
        listener: (context, state) {
          if (state.statusMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.statusMessage!)));
          }
        },
        builder: (context, state) {
          final settings = state.settings;
          final activePalette = JCAppThemePalette.fromId(settings.themePalette);
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                backgroundColor: Colors.white.withValues(
                                  alpha: 0.18,
                                ),
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(LucideIcons.arrowLeft, size: 19),
                              onPressed: () => context.pop(),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.settingsTitle,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${l10n.themeLabel} • ${l10n.languageLabel} • ${l10n.voiceSpeedLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  activePalette.previewStart,
                                  activePalette.previewEnd,
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.85),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              LucideIcons.palette,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ResponsiveConstrainedContainer(
                      maxWidth: Breakpoints.readingMaxWidth,
                      padding: EdgeInsets.fromLTRB(
                        pagePad.left,
                        AppSpacing.md,
                        pagePad.right,
                        AppSpacing.xl + bottomInset,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          JCStaggeredEntrance(
                            index: 0,
                            child: AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.themeLabel,
                                    style: textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  SegmentedButton<ThemeMode>(
                                    segments: [
                                      ButtonSegment(
                                        value: ThemeMode.light,
                                        icon: const Icon(
                                          LucideIcons.sun,
                                          size: 16,
                                        ),
                                        label: Text(l10n.themeLight),
                                      ),
                                      ButtonSegment(
                                        value: ThemeMode.dark,
                                        icon: const Icon(
                                          LucideIcons.moon,
                                          size: 16,
                                        ),
                                        label: Text(l10n.themeDark),
                                      ),
                                      ButtonSegment(
                                        value: ThemeMode.system,
                                        icon: const Icon(
                                          LucideIcons.monitor,
                                          size: 16,
                                        ),
                                        label: Text(l10n.themeSystem),
                                      ),
                                    ],
                                    selected: {themeMode},
                                    onSelectionChanged: (sel) => context
                                        .read<ThemeCubit>()
                                        .setThemeMode(sel.first),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n.appColorLabel,
                                              style: textTheme.titleMedium,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              l10n.appColorSubtitle,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: colors.secondaryText,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.brandSoft,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: colors.brand.withValues(
                                              alpha: 0.28,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Container(
                                              width: 10,
                                              height: 10,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                gradient: LinearGradient(
                                                  colors: [
                                                    activePalette.previewStart,
                                                    activePalette.previewEnd,
                                                  ],
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              JCDomainL10n.themePaletteName(
                                                context,
                                                activePalette,
                                              ),
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                    color: colors.brand,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Wrap(
                                    spacing: AppSpacing.sm,
                                    runSpacing: AppSpacing.sm,
                                    children: [
                                      for (final palette
                                          in JCAppThemePalette.values)
                                        _ThemePaletteSwatchTile(
                                          palette: palette,
                                          label: JCDomainL10n.themePaletteName(
                                            context,
                                            palette,
                                          ),
                                          selected:
                                              activePalette == palette,
                                          onTap: () => context
                                              .read<SettingsBloc>()
                                              .add(
                                                SettingsUpdated(
                                                  settings.copyWith(
                                                    themePalette: palette.id,
                                                  ),
                                                ),
                                              ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.lg),
                                  Text(
                                    l10n.languageLabel,
                                    style: textTheme.titleMedium,
                                  ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    for (final lang in [
                                      (
                                        id: 'English',
                                        native: '',
                                        display:
                                            JCDomainL10n.localizedLanguageName(
                                              context,
                                              'English',
                                            ),
                                      ),
                                      (
                                        id: 'Telugu',
                                        native:
                                            JCDomainL10n.langCode(context) ==
                                                'en'
                                            ? 'తెలుగు · '
                                            : '',
                                        display:
                                            JCDomainL10n.localizedLanguageName(
                                              context,
                                              'Telugu',
                                            ),
                                      ),
                                      (
                                        id: 'Hindi',
                                        native:
                                            JCDomainL10n.langCode(context) ==
                                                'en'
                                            ? 'हिन्दी · '
                                            : '',
                                        display:
                                            JCDomainL10n.localizedLanguageName(
                                              context,
                                              'Hindi',
                                            ),
                                      ),
                                    ])
                                      ChoiceChip(
                                        label: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (lang.native.isNotEmpty)
                                              Text(lang.native),
                                            Text(lang.display),
                                          ],
                                        ),
                                        selected:
                                            settings.preferredLanguage ==
                                            lang.id,
                                        onSelected: (_) {
                                          context.read<SettingsBloc>().add(
                                            SettingsUpdated(
                                              settings.copyWith(
                                                preferredLanguage: lang.id,
                                              ),
                                            ),
                                          );
                                          final hp = context
                                              .read<HealthProfileBloc>()
                                              .state
                                              .profile;
                                          context.read<HealthProfileBloc>().add(
                                            HealthProfileUpdated(
                                              hp.copyWith(
                                                preferredLanguage: lang.id,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.base),
                                Text(
                                  l10n.voiceSpeedLabel,
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    for (final speed in [
                                      (rate: 0.28, label: l10n.voiceSpeedSlow),
                                      (rate: 0.34, label: l10n.voiceSpeedCalm),
                                      (
                                        rate: 0.42,
                                        label: l10n.voiceSpeedNormal,
                                      ),
                                    ])
                                      ChoiceChip(
                                        label: Text(speed.label),
                                        selected:
                                            (settings.ttsSpeechRate -
                                                    speed.rate)
                                                .abs() <
                                            0.03,
                                        onSelected: (_) =>
                                            context.read<SettingsBloc>().add(
                                              SettingsUpdated(
                                                settings.copyWith(
                                                  ttsSpeechRate: speed.rate,
                                                ),
                                              ),
                                            ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        JCStaggeredEntrance(
                          index: 1,
                          child: AppCard(
                            child: Column(
                              children: [
                                _SettingsActionRow(
                                  icon: LucideIcons.heartPulse,
                                  tint: colors.brand,
                                  title: l10n.healthProfileTitle,
                                  subtitle:
                                      '${l10n.allergyLabel} • ${l10n.dietLabel}',
                                  onTap: () => context.push('/profile/health'),
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.server,
                                  tint: colors.brandSecondary,
                                  title: l10n.backendAiTitle,
                                  subtitle: settings.useBackendAi
                                      ? (settings.backendBaseUrl.isEmpty
                                            ? AppEnv.apiBaseUrl
                                            : settings.backendBaseUrl)
                                      : l10n.backendAiSubtitle,
                                  onTap: () => _showBackendConfigSheet(
                                    context,
                                    settings,
                                  ),
                                ),
                                Divider(color: colors.divider),
                                SwitchListTile.adaptive(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(l10n.safetyAlertsLabel),
                                  value: settings.pushRecallAlerts,
                                  onChanged: (v) =>
                                      context.read<SettingsBloc>().add(
                                        SettingsUpdated(
                                          settings.copyWith(
                                            pushRecallAlerts: v,
                                          ),
                                        ),
                                      ),
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.volume2,
                                  tint: colors.brandSecondary,
                                  title: l10n.testVoiceLabel,
                                  subtitle: JCDomainL10n.localizedLanguageName(
                                    context,
                                    settings.preferredLanguage,
                                  ),
                                  onTap: () async {
                                    final langCode =
                                        switch (settings.preferredLanguage) {
                                          'Telugu' => 'te-IN',
                                          'Hindi' => 'hi-IN',
                                          _ => 'en-IN',
                                        };
                                    await sl<PlatformCapabilitiesService>()
                                        .speak(
                                          text: l10n.testVoiceSample,
                                          languageCode: langCode,
                                          speechRate: settings.ttsSpeechRate,
                                        );
                                  },
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.shield,
                                  tint: colors.info,
                                  title: l10n.privacyDataLabel,
                                  subtitle: l10n.detailsToggle,
                                  onTap: () =>
                                      context.push('/settings/privacy'),
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.accessibility,
                                  tint: colors.accentTeal,
                                  title: l10n.accessibilityLabel,
                                  subtitle: l10n.themeLabel,
                                  onTap: () =>
                                      context.push('/settings/accessibility'),
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.sparkles,
                                  tint: colors.brand,
                                  title: l10n.replayIntro,
                                  subtitle: l10n.onboardingTag1,
                                  onTap: () async {
                                    await context
                                        .read<OnboardingCubit>()
                                        .resetOnboarding();
                                    if (context.mounted) {
                                      context.go('/onboarding');
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        JCStaggeredEntrance(
                          index: 2,
                          child: AppCard(
                            child: Column(
                              children: [
                                _SettingsActionRow(
                                  icon: LucideIcons.circleHelp,
                                  tint: colors.brand,
                                  title: l10n.helpSupportLabel,
                                  subtitle: l10n.helpSupportSubtitle,
                                  onTap: () => showJCBottomSheet<void>(
                                    context,
                                    title: l10n.helpSupportLabel,
                                    child: Text(l10n.helpSupportBody),
                                  ),
                                ),
                                Divider(color: colors.divider),
                                _SettingsActionRow(
                                  icon: LucideIcons.info,
                                  tint: colors.info,
                                  title: l10n.aboutAppLabel,
                                  subtitle:
                                      'v${AppConstants.appVersion} • ${l10n.tagline}',
                                  onTap: () => showJCBottomSheet<void>(
                                    context,
                                    title: l10n.aboutAppLabel,
                                    child: Text(
                                      '${l10n.appName} — ${l10n.tagline}\n\n'
                                      '${l10n.medicalDisclaimerFull}',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        JCSecondaryButton(
                          label: l10n.deleteAccountLabel,
                          icon: LucideIcons.userX,
                          foregroundColor: colors.critical,
                          borderColor: colors.critical.withValues(alpha: 0.45),
                          expand: true,
                          onPressed: () async {
                            final ok = await showJCConfirmationDialog(
                              context,
                              title: l10n.deleteAccountConfirmTitle,
                              message: l10n.deleteAccountConfirmMsg,
                              confirmLabel: l10n.deleteAccountLabel,
                              isDestructive: true,
                            );
                            if (ok && context.mounted) {
                              context.read<SettingsBloc>().add(
                                const SettingsDemoDataCleared(),
                              );
                              context.read<HistoryBloc>().add(
                                const HistoryAllCleared(),
                              );
                              context.read<HealthProfileBloc>().add(
                                const HealthProfileResetRequested(),
                              );
                              context.read<AuthBloc>().add(
                                const AuthDeleteAccountRequested(),
                              );
                              context.go('/login');
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        JCSecondaryButton(
                          label: l10n.logoutLabel,
                          icon: LucideIcons.logOut,
                          expand: true,
                          onPressed: () {
                            context.read<AuthBloc>().add(
                              const AuthLogoutRequested(),
                            );
                            context.go('/login');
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
}

class _ThemePaletteSwatchTile extends StatelessWidget {
  const _ThemePaletteSwatchTile({
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final JCAppThemePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: AnimationConfig.effectiveDuration(
            context,
            AnimationConfig.fast,
          ),
          curve: AnimationConfig.standardCurve,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? palette.previewStart.withValues(alpha: 0.12)
                : colors.subtleSurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? palette.previewStart : colors.divider,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [palette.previewStart, palette.previewEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: palette.previewStart.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: AnimatedScale(
                  scale: selected ? 1.0 : 0.0,
                  duration: AnimationConfig.effectiveDuration(
                    context,
                    AnimationConfig.fast,
                  ),
                  child: const Icon(
                    LucideIcons.check,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: selected ? colors.primaryText : colors.secondaryText,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrivacySettingsPage extends StatelessWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.privacyDataTitle,
        subtitle: l10n.privacyDataSubtitle,
      ),
      body: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final settings = state.settings;
            return ResponsiveConstrainedContainer(
              maxWidth: Breakpoints.readingMaxWidth,
              child: ListView(
                children: [
                  JCDisclaimerBanner(
                    shortTitle: l10n.privacyDisclaimerTitle,
                    text: l10n.privacyDisclaimerBody,
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AppCard(
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.saveLocalHistoryTitle),
                          subtitle: Text(l10n.saveLocalHistorySub),
                          value: settings.saveLocalHistory,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(
                              settings.copyWith(saveLocalHistory: v),
                            ),
                          ),
                        ),
                        Divider(color: colors.divider),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.crashDiagnosticsTitle),
                          subtitle: Text(l10n.crashDiagnosticsSub),
                          value: settings.analyticsOptIn,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(
                              settings.copyWith(analyticsOptIn: v),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  JCSecondaryButton(
                    label: l10n.clearAllLocalDataBtn,
                    icon: LucideIcons.trash2,
                    foregroundColor: colors.critical,
                    borderColor: colors.critical.withValues(alpha: 0.45),
                    expand: true,
                    onPressed: () async {
                      final ok = await showJCConfirmationDialog(
                        context,
                        title: l10n.clearLocalDataConfirmTitle,
                        message: l10n.clearLocalDataConfirmMsg,
                        confirmLabel: l10n.clearDataConfirmBtn,
                        isDestructive: true,
                      );
                      if (ok && context.mounted) {
                        context.read<SettingsBloc>().add(
                          const SettingsDemoDataCleared(),
                        );
                        context.read<HistoryBloc>().add(
                          const HistoryAllCleared(),
                        );
                        context.read<HealthProfileBloc>().add(
                          const HealthProfileResetRequested(),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AccessibilitySettingsPage extends StatelessWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.accessibilityLabel,
        subtitle: l10n.accessibilitySubtitle,
      ),
      body: SafeArea(
        child: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            final settings = state.settings;
            return ResponsiveConstrainedContainer(
              maxWidth: Breakpoints.readingMaxWidth,
              child: ListView(
                children: [
                  AppCard(
                    child: Column(
                      children: [
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.reduceMotionTitle),
                          subtitle: Text(l10n.reduceMotionSub),
                          value: settings.reducedMotion,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(
                              settings.copyWith(reducedMotion: v),
                            ),
                          ),
                        ),
                        Divider(color: colors.divider),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.highContrastTitle),
                          subtitle: Text(l10n.highContrastSub),
                          value: settings.highContrast,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(settings.copyWith(highContrast: v)),
                          ),
                        ),
                        Divider(color: colors.divider),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.largeTextTitle),
                          subtitle: Text(l10n.largeTextSub),
                          value: settings.largeTextBoost,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(
                              settings.copyWith(largeTextBoost: v),
                            ),
                          ),
                        ),
                        Divider(color: colors.divider),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.plainLanguageTitle),
                          subtitle: Text(l10n.plainLanguageSub),
                          value: settings.simplifiedLanguage,
                          onChanged: (v) => context.read<SettingsBloc>().add(
                            SettingsUpdated(
                              settings.copyWith(simplifiedLanguage: v),
                            ),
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
      ),
    );
  }
}

class _SettingsActionRow extends StatelessWidget {
  const _SettingsActionRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: AppRadius.mdAll,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: tint),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Icon(
              LucideIcons.chevronRight,
              size: 18,
              color: colors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }
}

class _BackendConfigSheetBody extends StatefulWidget {
  const _BackendConfigSheetBody({required this.initialSettings});

  final AppSettings initialSettings;

  @override
  State<_BackendConfigSheetBody> createState() =>
      _BackendConfigSheetBodyState();
}

class _BackendConfigSheetBodyState extends State<_BackendConfigSheetBody> {
  late final TextEditingController _urlController;
  late bool _useBackendAi;
  bool _testing = false;
  bool? _connected;

  @override
  void initState() {
    super.initState();
    _useBackendAi = widget.initialSettings.useBackendAi;
    _urlController = TextEditingController(
      text: widget.initialSettings.backendBaseUrl.isEmpty
          ? AppEnv.apiBaseUrl
          : widget.initialSettings.backendBaseUrl,
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() {
      _testing = true;
      _connected = null;
    });
    final ok = await sl<ApiClient>().checkHealth(
      baseUrlOverride: _urlController.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _testing = false;
      _connected = ok;
    });
  }

  void _save() {
    final trimmed = _urlController.text.trim();
    final updatedUrl = trimmed == AppEnv.apiBaseUrl ? '' : trimmed;
    final next = widget.initialSettings.copyWith(
      useBackendAi: _useBackendAi,
      backendBaseUrl: updatedUrl,
    );
    sl<ApiClient>().setBaseUrl(next.backendBaseUrl);
    context.read<SettingsBloc>().add(SettingsUpdated(next));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.backendAiTitle),
          subtitle: Text(l10n.backendAiSubtitle, style: textTheme.bodySmall),
          value: _useBackendAi,
          onChanged: (v) => setState(() => _useBackendAi = v),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          controller: _urlController,
          label: l10n.backendUrlLabel,
          hintText: 'http://127.0.0.1:8000/api/v1',
          prefixIcon: LucideIcons.globe,
          keyboardType: TextInputType.url,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ActionChip(
              avatar: const Icon(LucideIcons.smartphone, size: 14),
              label: const Text('Phone (ADB 127.0.0.1)'),
              onPressed: () =>
                  _urlController.text = 'http://127.0.0.1:8000/api/v1',
            ),
            ActionChip(
              avatar: const Icon(LucideIcons.monitor, size: 14),
              label: const Text('Emulator (10.0.2.2)'),
              onPressed: () => _urlController.text = AppEnv.apiBaseUrl,
            ),
          ],
        ),
        if (_connected != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _connected!
                  ? colors.safeContainer
                  : colors.cautionContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  _connected!
                      ? LucideIcons.circleCheck
                      : LucideIcons.triangleAlert,
                  size: 17,
                  color: _connected! ? colors.safe : colors.caution,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _connected!
                        ? l10n.backendConnectedMsg
                        : l10n.backendOfflineMsg,
                    style: textTheme.bodySmall?.copyWith(
                      color: _connected! ? colors.safe : colors.caution,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: JCSecondaryButton(
                label: l10n.testConnectionBtn,
                icon: LucideIcons.activity,
                isLoading: _testing,
                onPressed: _testConnection,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: JCPrimaryButton(
                label: l10n.saveTooltip,
                icon: LucideIcons.check,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

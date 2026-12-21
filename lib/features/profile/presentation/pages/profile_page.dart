import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../shared/models/user_and_alert_models.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../onboarding/presentation/bloc/onboarding_cubit.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/theme_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final user = context.select<AuthBloc, DemoUser>(
      (b) => b.state.user ?? DemoUser.guest,
    );
    final profile = context.select((HealthProfileBloc b) => b.state.profile);
    final savedCount = context.select<ProductBloc, int>(
      (b) => b.state.savedIds.length,
    );
    final themePaletteId = context.select<SettingsBloc, String>(
      (b) => b.state.settings.themePalette,
    );
    final activePalette = JCAppThemePalette.fromId(themePaletteId);
    final themeMode = context.watch<ThemeCubit>().state;

    final l10n = context.l10n;
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JCStaggeredEntrance(
                  index: 0,
                  child: JCFullBleedArchHeader(
                    gradient: JCGradients.appArch(
                      colors,
                      Theme.of(context).brightness == Brightness.dark,
                    ),
                    archDepth: 18,
                    bottomPadding: 16,
                    child: Row(
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 2,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                user.name.isNotEmpty
                                    ? user.name[0].toUpperCase()
                                    : 'J',
                                style: textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7BE07A),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: colors.brandDeep,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: AppSpacing.base),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user.isGuest ? l10n.guestModeLabel : user.email,
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.86),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        if (user.isGuest)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colors.heroStart,
                            ),
                            onPressed: () => context.push('/login'),
                            child: Text(l10n.loginButton),
                          )
                        else
                          IconButton.filledTonal(
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.16,
                              ),
                              foregroundColor: Colors.white,
                            ),
                            tooltip: l10n.settingsTitle,
                            icon: const Icon(LucideIcons.settings),
                            onPressed: () => context.push('/settings'),
                          ),
                      ],
                    ),
                  ),
                ),
                ResponsiveConstrainedContainer(
                  maxWidth: 960,
                  padding: EdgeInsets.fromLTRB(
                    pagePad.left,
                    AppSpacing.md,
                    pagePad.right,
                    104 + bottomInset,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    const SizedBox(height: AppSpacing.md),
                    JCStaggeredEntrance(
                      index: 2,
                      child: JCHealthProfileCard(
                        profile: profile,
                        compact: true,
                        onEdit: () => context.push('/profile/health'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    JCStaggeredEntrance(
                      index: 3,
                      child: JCSectionHeader(title: l10n.profileToolsTitle),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ResponsiveWrapGrid(
                      compactColumns: 1,
                      mediumColumns: 2,
                      expandedColumns: 2,
                      largeColumns: 2,
                      children: [
                        _ProfileTile(
                          index: 4,
                          icon: LucideIcons.heartPulse,
                          tint: colors.brand,
                          title: l10n.healthProfileTitle,
                          subtitle:
                              '${profile.allergies.length} ${l10n.allergyLabel} • ${JCDomainL10n.diet(context, profile.dietaryPreference)}',
                          onTap: () => context.push('/profile/health'),
                        ),
                        _ProfileTile(
                          index: 5,
                          icon: LucideIcons.bookmark,
                          tint: colors.brandSecondary,
                          title: '${l10n.savedProducts} ($savedCount)',
                          subtitle: l10n.savedProductDone,
                          onTap: () => context.go('/saved'),
                        ),
                        _ProfileTile(
                          index: 6,
                          icon: LucideIcons.flaskConical,
                          tint: colors.heroStart,
                          title: l10n.ingredientExplorer,
                          subtitle: l10n.popularIngredients,
                          onTap: () => context.push('/ingredients'),
                        ),
                        _ProfileTile(
                          index: 7,
                          icon: LucideIcons.fileWarning,
                          tint: colors.brand,
                          title: l10n.consumerComplaints,
                          subtitle: 'PDF • Share',
                          onTap: () => context.push('/complaints'),
                        ),
                        _ProfileTile(
                          index: 8,
                          icon: LucideIcons.calendarClock,
                          tint: colors.brandSecondary,
                          title: l10n.expiryCheckerTitle,
                          subtitle: l10n.scanAProduct,
                          onTap: () => context.push('/expiry-checker'),
                        ),
                        _ProfileTile(
                          index: 9,
                          icon: LucideIcons.mic,
                          tint: colors.accentTeal,
                          title: l10n.voiceHelp,
                          subtitle: 'English • తెలుగు • हिन्दी',
                          onTap: () => context.push('/voice-assistant'),
                        ),
                        _ProfileTile(
                          index: 10,
                          icon: LucideIcons.bell,
                          tint: colors.brandDeep,
                          title: l10n.notificationsTitle,
                          subtitle: l10n.safetyAlertsLabel,
                          onTap: () => context.push('/notifications'),
                        ),
                        _ProfileTile(
                          index: 11,
                          icon: themeMode == ThemeMode.dark
                              ? LucideIcons.sun
                              : LucideIcons.moon,
                          tint: colors.heroEnd,
                          title:
                              '${l10n.themeLabel} (${themeMode.name.toUpperCase()})',
                          subtitle: JCDomainL10n.themePaletteName(
                            context,
                            activePalette,
                          ),
                          onTap: () => context.read<ThemeCubit>().toggleTheme(),
                        ),
                        _ProfileTile(
                          index: 12,
                          icon: LucideIcons.palette,
                          tint: colors.brand,
                          title: l10n.settingsTitle,
                          subtitle:
                              '${JCDomainL10n.themePaletteName(context, activePalette)} • ${l10n.languageLabel}',
                          onTap: () => context.push('/settings'),
                        ),
                        _ProfileTile(
                          index: 13,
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
                        _ProfileTile(
                          index: 14,
                          icon: LucideIcons.logOut,
                          tint: colors.critical,
                          title: l10n.logoutLabel,
                          subtitle: l10n.loginTitle,
                          onTap: () async {
                            final ok = await showJCConfirmationDialog(
                              context,
                              title: '${l10n.logoutLabel}?',
                              message: l10n.signInSubtext,
                              confirmLabel: l10n.logoutLabel,
                            );
                            if (ok && context.mounted) {
                              context.read<AuthBloc>().add(
                                const AuthLogoutRequested(),
                              );
                              context.go('/login');
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.tint,
    this.index = 0,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color tint;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return JCStaggeredEntrance(
      index: index,
      child: AppCard(
        onTap: onTap,
        gradient: JCGradients.categoryTile(tint, colors, isDark),
        borderColor: tint.withValues(alpha: isDark ? 0.30 : 0.20),
        padding: const EdgeInsets.all(AppSpacing.base),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: JCGradients.iconSphere(
                  tint,
                  Color.lerp(tint, Colors.black, 0.16)!,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: tint.withValues(alpha: 0.24),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Icon(icon, size: 20, color: Colors.white),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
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

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../features/health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../animations/animation_config.dart';
import '../responsive/breakpoints.dart';
import '../responsive/responsive_layout.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'jc_buttons.dart';
import 'jc_cards.dart';
import 'jc_feedback.dart';
import 'jc_inputs.dart';
import 'jc_risk_widgets.dart';

export 'jc_buttons.dart';
export 'jc_cards.dart';
export 'jc_feedback.dart';
export 'jc_inputs.dart';
export 'jc_risk_widgets.dart';

/// 1-tap multilingual pill switcher (English / తెలుగు / हिन्दी) that updates
/// both app UI localization and HealthProfile preferred language live.
class JCLanguageSwitchPill extends StatelessWidget {
  const JCLanguageSwitchPill({super.key, this.compact = false});

  final bool compact;

  static const _options = [
    (key: 'English', shortLabel: 'EN', fullLabel: 'English'),
    (key: 'Telugu', shortLabel: 'తె', fullLabel: 'తెలుగు'),
    (key: 'Hindi', shortLabel: 'हि', fullLabel: 'हिन्दी'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final current = context.select<SettingsBloc, String>(
      (b) => b.state.settings.preferredLanguage,
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.subtleSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final opt in _options)
            GestureDetector(
              onTap: () {
                final settingsBloc = context.read<SettingsBloc>();
                settingsBloc.add(
                  SettingsUpdated(
                    settingsBloc.state.settings.copyWith(
                      preferredLanguage: opt.key,
                    ),
                  ),
                );
                final hpBloc = context.read<HealthProfileBloc>();
                hpBloc.add(
                  HealthProfileUpdated(
                    hpBloc.state.profile.copyWith(
                      preferredLanguage: opt.key,
                    ),
                  ),
                );
              },
              child: AnimatedContainer(
                duration: AnimationConfig.effectiveDuration(
                  context,
                  AnimationConfig.fast,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 11,
                  vertical: compact ? 5 : 6,
                ),
                decoration: BoxDecoration(
                  color: current == opt.key ? colors.brand : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  compact ? opt.shortLabel : opt.fullLabel,
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w700,
                    color: current == opt.key
                        ? Colors.white
                        : colors.primaryText,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

typedef PrimaryButton = JCPrimaryButton;
typedef SecondaryButton = JCSecondaryButton;
typedef CustomTextField = AppTextField;
typedef SearchField = JCSearchBar;
typedef ProductCard = JCProductCard;
typedef HealthInsightCard = JCHealthProfileCard;
typedef CustomAppBar = JCCustomAppBar;
typedef EmptyStateWidget = JCEmptyState;
typedef ErrorWidgetView = JCErrorState;
typedef AnimatedProgressIndicator = JCAnimatedProgress;

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key, this.message = 'Loading...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: colors.brand),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class ShimmerPlaceholder extends StatelessWidget {
  const ShimmerPlaceholder({
    super.key,
    this.width = double.infinity,
    this.height = 84,
    this.borderRadius = AppRadius.xl,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    if (AnimationConfig.reduceMotion(context)) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.subtleSurface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      );
    }
    return Shimmer.fromColors(
      baseColor: colors.subtleSurface,
      highlightColor: colors.surface,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: colors.subtleSurface,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

class NutritionCard extends StatelessWidget {
  const NutritionCard({
    super.key,
    required this.label,
    required this.valueText,
    this.subtitle,
    this.progress,
    this.accentColor,
    this.icon = LucideIcons.activity,
  });

  final String label;
  final String valueText;
  final String? subtitle;
  final double? progress;
  final Color? accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = accentColor ?? colors.brand;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      gradient: JCGradients.categoryTile(color, colors, isDark),
      borderColor: color.withValues(alpha: 0.26),
      elevated: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            valueText,
            style: textTheme.titleLarge?.copyWith(
              color: colors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall,
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress!.clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: colors.surface.withValues(alpha: 0.7),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class StatusCard extends StatelessWidget {
  const StatusCard({
    super.key,
    required this.title,
    required this.description,
    required this.verdictColor,
    required this.verdictBackground,
    required this.icon,
    this.badgeText,
    this.footer,
  });

  final String title;
  final String description;
  final Color verdictColor;
  final Color verdictBackground;
  final IconData icon;
  final String? badgeText;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      gradient: JCGradients.statusWash(
        verdictColor,
        verdictBackground,
        colors,
        isDark,
      ),
      borderColor: verdictColor.withValues(alpha: 0.38),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    verdictColor,
                    verdictColor.withValues(alpha: 0.78),
                  ),
                  borderRadius: AppRadius.lgAll,
                  boxShadow: [
                    BoxShadow(
                      color: verdictColor.withValues(alpha: 0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badgeText != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: verdictColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          badgeText!,
                          style: textTheme.labelSmall?.copyWith(
                            color: verdictColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    Text(
                      title,
                      style: textTheme.titleLarge?.copyWith(
                        color: verdictColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: textTheme.bodyMedium),
          if (footer != null) ...[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

class JCBottomArchClipper extends CustomClipper<Path> {
  const JCBottomArchClipper({this.archDepth = 20.0});

  final double archDepth;

  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - archDepth)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + archDepth * 0.85,
        size.width,
        size.height - archDepth,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(JCBottomArchClipper oldClipper) =>
      oldClipper.archDepth != archDepth;
}

class JCFullBleedArchHeader extends StatelessWidget {
  const JCFullBleedArchHeader({
    super.key,
    required this.child,
    this.gradient,
    this.archDepth = 20.0,
    this.bottomPadding,
    this.showAmbientOrbs = true,
  });

  final Widget child;
  final Gradient? gradient;
  final double archDepth;
  final double? bottomPadding;
  final bool showAmbientOrbs;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topInset = MediaQuery.paddingOf(context).top;
    final pagePad = context.adaptivePagePadding;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
      ),
      child: ClipPath(
        clipper: JCBottomArchClipper(archDepth: archDepth),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: gradient ?? JCGradients.appArch(colors, isDark),
          ),
          child: Stack(
            children: [
              if (showAmbientOrbs) ...[
                Positioned(
                  right: -36,
                  top: -28,
                  child: IgnorePointer(
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: -24,
                  bottom: -18,
                  child: IgnorePointer(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            const Color(0xFFFFE599).withValues(alpha: 0.14),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              ResponsiveConstrainedContainer(
                padding: EdgeInsets.fromLTRB(
                  pagePad.left,
                  topInset + AppSpacing.sm + 4,
                  pagePad.right,
                  (bottomPadding ?? AppSpacing.lg) + archDepth,
                ),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScannerFrame extends StatelessWidget {
  const ScannerFrame({
    super.key,
    required this.child,
    this.borderColor,
  });

  final Widget child;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.heroAll,
        border: Border.all(
          color: borderColor ?? colors.brand.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

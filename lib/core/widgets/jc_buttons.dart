import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/animation_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class JCPrimaryButton extends StatelessWidget {
  const JCPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.backgroundColor,
    this.foregroundColor,
    this.gradient,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveGradient = backgroundColor == null
        ? (gradient ?? JCGradients.ctaPrimary(colors, isDark))
        : null;
    final radius = BorderRadius.circular(AppRadius.md + 4);
    final disabled = isLoading || onPressed == null;

    final button = FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: effectiveGradient == null
            ? backgroundColor
            : Colors.transparent,
        disabledBackgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        foregroundColor: foregroundColor ?? Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: Colors.white,
              ),
            )
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
    );

    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        gradient: disabled ? null : effectiveGradient,
        color: disabled
            ? colors.mutedText.withValues(alpha: 0.28)
            : (effectiveGradient == null ? backgroundColor : null),
        borderRadius: radius,
        boxShadow: (disabled || isDark)
            ? null
            : [
                BoxShadow(
                  color: (backgroundColor ?? colors.brand)
                      .withValues(alpha: 0.26),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: button,
    );

    return JCPressableScale(
      onTap: disabled ? null : onPressed,
      child: expand
          ? SizedBox(width: double.infinity, child: decorated)
          : decorated,
    );
  }
}

class JCSecondaryButton extends StatelessWidget {
  const JCSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.isLoading = false,
    this.foregroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool isLoading;
  final Color? foregroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final fg = foregroundColor ?? colors.brandDeep;
    final button = OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: fg,
        minimumSize: const Size(48, 48),
        side: BorderSide(
          color: borderColor ?? colors.brand.withValues(alpha: 0.28),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md + 4),
        ),
      ),
      child: isLoading
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: fg,
              ),
            )
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
    );

    return JCPressableScale(
      onTap: isLoading ? null : onPressed,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}

class JCIconButton extends StatelessWidget {
  const JCIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: backgroundColor ?? colors.subtleSurface,
          borderRadius: AppRadius.mdAll,
          child: InkWell(
            borderRadius: AppRadius.mdAll,
            onTap: onPressed,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: iconColor ?? colors.primaryText,
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: colors.critical,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badgeCount > 9 ? '9+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class JCScanButton extends StatelessWidget {
  const JCScanButton({
    super.key,
    required this.onPressed,
    this.label = 'Scan Product',
    this.compact = false,
  });

  final VoidCallback onPressed;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Tooltip(
      message: label,
      child: JCPressableScale(
        onTap: onPressed,
        child: Semantics(
          button: true,
          label: label,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(AppRadius.hero),
              child: Ink(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? AppSpacing.md : AppSpacing.lg,
                  vertical: compact ? AppSpacing.md : AppSpacing.base,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colors.brandDeep, colors.brand],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.hero),
                  boxShadow: [
                    BoxShadow(
                      color: colors.brand.withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.scanLine,
                      color: Colors.white,
                      size: 20,
                    ),
                    if (!compact) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

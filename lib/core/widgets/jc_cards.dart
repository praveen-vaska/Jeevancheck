import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/jc_domain_l10n.dart';
import '../../app/localization/l10n_ext.dart';
import '../../shared/models/analysis_models.dart';
import '../../shared/models/health_profile.dart';
import '../../shared/models/product_models.dart';
import '../../shared/models/user_and_alert_models.dart';
import '../animations/animation_config.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'jc_product_image.dart';
import 'jc_risk_widgets.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.gradient,
    this.borderColor,
    this.borderRadius = AppRadius.xl,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final double borderRadius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final box = Container(
      decoration: BoxDecoration(
        color: gradient == null ? (backgroundColor ?? colors.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color:
              borderColor ??
              colors.divider.withValues(alpha: isDark ? 0.9 : 0.65),
        ),
        boxShadow: (!elevated || isDark)
            ? null
            : [
                BoxShadow(
                  color: (borderColor ?? colors.brandDeep).withValues(
                    alpha: 0.08,
                  ),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.base),
            child: child,
          ),
        ),
      ),
    );

    if (onTap == null) return box;
    return JCPressableScale(onTap: onTap, child: box);
  }
}

class JCProductCard extends StatelessWidget {
  const JCProductCard({
    super.key,
    required this.product,
    required this.level,
    required this.onTap,
    this.hasPersonalizedAlert = false,
    this.isSaved = false,
    this.onToggleSave,
    this.onSpeak,
    this.trailingAction,
    this.subtitleNote,
    this.heroTagPrefix = 'product',
  });

  final Product product;
  final SafetyLevel level;
  final VoidCallback onTap;
  final bool hasPersonalizedAlert;
  final bool isSaved;
  final VoidCallback? onToggleSave;
  final VoidCallback? onSpeak;
  final Widget? trailingAction;
  final String? subtitleNote;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final pName = JCDomainL10n.productName(context, product);
    final pBrand = JCDomainL10n.productBrand(context, product)
        .replaceAll(' (Demo)', '')
        .replaceAll(' (డెమో)', '')
        .replaceAll(' (डेमो)', '')
        .trim();
    final pCat = JCDomainL10n.category(context, product.category);
    final pLevel = JCDomainL10n.safetyShort(context, level);
    final levelFg = level.foreground(colors);
    final levelBg = level.background(colors);

    return Semantics(
      label: '$pName, $pBrand, $pLevel',
      button: true,
      child: AppCard(
        onTap: onTap,
        gradient: LinearGradient(
          colors: isDark
              ? [colors.surface, Color.lerp(colors.surface, levelFg, 0.14)!]
              : [
                  Colors.white,
                  Color.lerp(Colors.white, levelBg, 0.45)!,
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderColor: levelFg.withValues(alpha: isDark ? 0.30 : 0.20),
        borderRadius: 22,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            JCProductImage(
              product: product,
              width: 68,
              height: 68,
              showCategoryTag: false,
              heroTag: '${heroTagPrefix}_${product.id}',
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          pName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (onToggleSave != null)
                        IconButton(
                          tooltip: isSaved
                              ? l10n.savedTooltip
                              : l10n.saveProduct,
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border,
                            size: 20,
                            color: isSaved
                                ? colors.brand
                                : colors.secondaryText,
                          ),
                          onPressed: onToggleSave,
                        ),
                      ?trailingAction,
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$pBrand • $pCat',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                JCRiskBadge(level: level, compact: true),
                                if (hasPersonalizedAlert)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.sm,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.highConcernContainer,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          LucideIcons.userCheck,
                                          size: 12,
                                          color: colors.highConcern,
                                        ),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            JCDomainL10n.langCode(context) ==
                                                    'en'
                                                ? 'For You'
                                                : l10n.profileNoteBadge,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: colors.highConcern,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            if (subtitleNote != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                subtitleNote!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (onSpeak != null) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Semantics(
                          button: true,
                          label: l10n.listenToAnalysis,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: onSpeak,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                gradient: JCGradients.iconSphere(
                                  colors.heroStart,
                                  colors.heroEnd,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: isDark
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: colors.brand.withValues(
                                            alpha: 0.22,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                              ),
                              child: const Icon(
                                LucideIcons.volume2,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class JCIngredientCard extends StatefulWidget {
  const JCIngredientCard({
    super.key,
    required this.ingredient,
    this.isAllergenMatch = false,
  });

  final IngredientInfo ingredient;
  final bool isAllergenMatch;

  @override
  State<JCIngredientCard> createState() => _JCIngredientCardState();
}

class _JCIngredientCardState extends State<JCIngredientCard> {
  bool _expanded = false;

  SafetyLevel get _mappedLevel {
    if (widget.isAllergenMatch) return SafetyLevel.critical;
    return switch (widget.ingredient.concernLevel) {
      IngredientConcernLevel.low => SafetyLevel.safe,
      IngredientConcernLevel.moderate => SafetyLevel.caution,
      IngredientConcernLevel.elevated => SafetyLevel.highConcern,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ing = widget.ingredient;
    final levelFg = _mappedLevel.foreground(colors);
    final levelBg = _mappedLevel.background(colors);

    return AppCard(
      onTap: () => setState(() => _expanded = !_expanded),
      gradient: JCGradients.statusWash(levelFg, levelBg, colors, isDark),
      borderColor: widget.isAllergenMatch
          ? colors.critical
          : levelFg.withValues(alpha: 0.25),
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _mappedLevel.background(colors),
                  borderRadius: AppRadius.mdAll,
                ),
                child: Icon(
                  _mappedLevel.icon,
                  size: 18,
                  color: _mappedLevel.foreground(colors),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      JCDomainL10n.ingredientName(context, ing),
                      style: textTheme.titleSmall,
                    ),
                    Text(
                      JCDomainL10n.ingredientPurpose(context, ing),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                flex: 0,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 118),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: JCRiskBadge(
                      level: _mappedLevel,
                      customLabel: widget.isAllergenMatch
                          ? context.l10n.allergenMatchChip
                          : JCDomainL10n.safetyShort(context, _mappedLevel),
                      compact: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AnimatedRotation(
                turns: _expanded ? 0.5 : 0,
                duration: AnimationConfig.effectiveDuration(
                  context,
                  AnimationConfig.fast,
                ),
                child: Icon(
                  LucideIcons.chevronDown,
                  size: 18,
                  color: colors.secondaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            JCDomainL10n.ingredientExplanation(context, ing),
            maxLines: _expanded ? null : 2,
            overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: textTheme.bodyMedium,
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: colors.subtleSurface,
                  borderRadius: AppRadius.mdAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final c in JCDomainL10n.ingredientConcerns(
                      context,
                      ing,
                    ))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: textTheme.bodySmall),
                            Expanded(
                              child: Text(c, style: textTheme.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    if (ing.detailedGuidance.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        JCDomainL10n.ingredientGuidance(context, ing),
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.primaryText,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      '${context.l10n.sourcePrefix}: ${JCDomainL10n.ingredientSource(context, ing)}',
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: AnimationConfig.effectiveDuration(
              context,
              AnimationConfig.fast,
            ),
          ),
        ],
      ),
    );
  }
}

class JCHealthProfileCard extends StatelessWidget {
  const JCHealthProfileCard({
    super.key,
    required this.profile,
    required this.onEdit,
    this.compact = false,
  });

  final HealthProfile profile;
  final VoidCallback onEdit;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    final l10n = context.l10n;
    final tags = <String>[
      if (profile.hasDiabetes) l10n.conditionDiabetes,
      if (profile.hasHighBloodPressure) l10n.conditionBp,
      if (profile.isPregnantOrNursing) l10n.conditionPregnancy,
      if (profile.hasSensitiveSkin) l10n.conditionSkin,
      ...profile.allergies.map((a) => JCDomainL10n.allergen(context, a.name)),
      if (profile.dietaryPreference != DietaryPreference.none)
        JCDomainL10n.diet(context, profile.dietaryPreference),
    ];

    if (compact) {
      return AppCard(
        onTap: onEdit,
        backgroundColor: colors.surface,
        borderColor: colors.divider,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: JCGradients.iconSphere(
                  colors.brandDeep,
                  colors.brandSecondary,
                ),
                borderRadius: AppRadius.mdAll,
              ),
              child: const Icon(
                LucideIcons.heartPulse,
                color: Colors.white,
                size: 19,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.healthProfileTitle, style: textTheme.titleSmall),
                  Text(
                    tags.isEmpty ? l10n.allergyLabel : tags.take(3).join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: colors.brand),
          ],
        ),
      );
    }

    return AppCard(
      gradient: JCGradients.healthBanner(
        colors,
        Theme.of(context).brightness == Brightness.dark,
      ),
      borderColor: colors.brand.withValues(alpha: 0.26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    colors.brandDeep,
                    colors.brandSecondary,
                  ),
                  borderRadius: AppRadius.mdAll,
                ),
                child: const Icon(
                  LucideIcons.heartPulse,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.healthProfileTitle, style: textTheme.titleMedium),
                    Text(
                      '${JCDomainL10n.ageGroup(context, profile.ageGroup)} • ${JCDomainL10n.localizedLanguageName(context, profile.preferredLanguage)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(LucideIcons.pencil, size: 15),
                label: Text(l10n.editProfile),
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in tags)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      tag,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.primaryText,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class JCAlertCard extends StatelessWidget {
  const JCAlertCard({super.key, required this.alert, this.onTap});

  final SafetyAlertItem alert;
  final VoidCallback? onTap;

  SafetyLevel get _level => switch (alert.type) {
    SafetyAlertType.verifiedRecall => SafetyLevel.critical,
    SafetyAlertType.officialWarning => SafetyLevel.highConcern,
    SafetyAlertType.savedProductUpdate => SafetyLevel.caution,
    SafetyAlertType.generalAwareness ||
    SafetyAlertType.appNotification => SafetyLevel.incomplete,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final accent =
        alert.type == SafetyAlertType.generalAwareness ||
            alert.type == SafetyAlertType.appNotification
        ? colors.info
        : _level.foreground(colors);

    return AppCard(
      onTap: onTap,
      gradient: JCGradients.statusWash(
        accent,
        accent.withValues(alpha: 0.14),
        colors,
        Theme.of(context).brightness == Brightness.dark,
      ),
      borderColor: accent.withValues(
        alpha: alert.isOfficialNotice ? 0.45 : 0.25,
      ),
      padding: const EdgeInsets.all(AppSpacing.md + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(
              alert.isOfficialNotice
                  ? LucideIcons.shieldAlert
                  : LucideIcons.bellRing,
              size: 19,
              color: accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        JCDomainL10n.alertType(context, alert.type),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      JCDomainL10n.localizedShortDate(
                        context,
                        alert.publishedAt,
                      ),
                      style: textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  JCDomainL10n.alertTitle(context, alert),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  JCDomainL10n.alertDescription(context, alert),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class JCNotificationTile extends StatelessWidget {
  const JCNotificationTile({
    super.key,
    required this.alert,
    required this.onTap,
    this.onMarkRead,
  });

  final SafetyAlertItem alert;
  final VoidCallback onTap;
  final VoidCallback? onMarkRead;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Stack(
      children: [
        JCAlertCard(alert: alert, onTap: onTap),
        if (!alert.isRead)
          Positioned(
            top: 12,
            right: 12,
            child: Tooltip(
              message: 'Unread alert',
              child: GestureDetector(
                onTap: onMarkRead,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: colors.brand,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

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
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../shared/models/analysis_models.dart';
import '../../../../shared/models/product_models.dart';

class IngredientsPage extends StatefulWidget {
  const IngredientsPage({super.key});

  @override
  State<IngredientsPage> createState() => _IngredientsPageState();
}

class _IngredientsPageState extends State<IngredientsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  IngredientConcernLevel? _concernFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    final items = MockIngredients.byId.values.where((ing) {
      if (_concernFilter != null && ing.concernLevel != _concernFilter) {
        return false;
      }
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return ing.name.toLowerCase().contains(q) ||
          JCDomainL10n.ingredientName(context, ing)
              .toLowerCase()
              .contains(q) ||
          ing.purpose.toLowerCase().contains(q) ||
          JCDomainL10n.ingredientPurpose(context, ing)
              .toLowerCase()
              .contains(q) ||
          ing.aliases.any((a) => a.toLowerCase().contains(q)) ||
          ing.simpleExplanation.toLowerCase().contains(q);
    }).toList();

    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.18),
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
                              l10n.ingredientExplorer,
                              style: textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.popularIngredients,
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.88),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                ResponsiveConstrainedContainer(
                  maxWidth: 1020,
                  padding: EdgeInsets.fromLTRB(
                    pagePad.left,
                    AppSpacing.md + 4,
                    pagePad.right,
                    bottomInset + AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      JCSearchBar(
                        controller: _searchController,
                        hintText: l10n.searchHint,
                        onChanged: (q) => setState(() => _query = q),
                        onClear: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: Text(l10n.filterAll),
                              selected: _concernFilter == null,
                              onSelected: (_) =>
                                  setState(() => _concernFilter = null),
                            ),
                            const SizedBox(width: 8),
                            for (final level in IngredientConcernLevel.values) ...[
                              FilterChip(
                                avatar: Icon(
                                  switch (level) {
                                    IngredientConcernLevel.low =>
                                      LucideIcons.leaf,
                                    IngredientConcernLevel.moderate =>
                                      LucideIcons.flaskConical,
                                    IngredientConcernLevel.elevated =>
                                      LucideIcons.triangleAlert,
                                  },
                                  size: 15,
                                  color: switch (level) {
                                    IngredientConcernLevel.low => colors.safe,
                                    IngredientConcernLevel.moderate =>
                                      colors.caution,
                                    IngredientConcernLevel.elevated =>
                                      colors.highConcern,
                                  },
                                ),
                                label: Text(
                                  JCDomainL10n.ingredientConcern(context, level),
                                ),
                                selected: _concernFilter == level,
                                onSelected: (_) =>
                                    setState(() => _concernFilter = level),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      if (items.isEmpty)
                        JCEmptyState(
                          title: l10n.noItemsFound,
                          description: l10n.searchHint,
                        )
                      else
                        ResponsiveWrapGrid(
                          compactColumns: 1,
                          mediumColumns: 2,
                          expandedColumns: 2,
                          largeColumns: 3,
                          children: [
                            for (int i = 0; i < items.length; i++)
                              JCStaggeredEntrance(
                                index: i,
                                child: _IngredientExplorerTile(
                                  ingredient: items[i],
                                  colors: colors,
                                  textTheme: textTheme,
                                  onTap: () => context
                                      .push('/ingredients/${items[i].id}'),
                                ),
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

class _IngredientExplorerTile extends StatelessWidget {
  const _IngredientExplorerTile({
    required this.ingredient,
    required this.colors,
    required this.textTheme,
    required this.onTap,
  });

  final IngredientInfo ingredient;
  final JCColorTokens colors;
  final TextTheme textTheme;
  final VoidCallback onTap;

  SafetyLevel get _mappedLevel => switch (ingredient.concernLevel) {
        IngredientConcernLevel.low => SafetyLevel.safe,
        IngredientConcernLevel.moderate => SafetyLevel.caution,
        IngredientConcernLevel.elevated => SafetyLevel.highConcern,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iName = JCDomainL10n.ingredientName(context, ingredient);
    final iPurpose = JCDomainL10n.ingredientPurpose(context, ingredient);
    final iExpl = JCDomainL10n.ingredientExplanation(context, ingredient);
    final iSource = JCDomainL10n.ingredientSource(context, ingredient);
    final allergens = ingredient.allergenTags
        .map((a) => JCDomainL10n.allergen(context, a))
        .join(', ');
    final levelFg = _mappedLevel.foreground(colors);
    final levelBg = _mappedLevel.background(colors);
    final icon = switch (ingredient.concernLevel) {
      IngredientConcernLevel.low => LucideIcons.leaf,
      IngredientConcernLevel.moderate => LucideIcons.flaskConical,
      IngredientConcernLevel.elevated => LucideIcons.triangleAlert,
    };

    return AppCard(
      onTap: onTap,
      gradient: JCGradients.statusWash(levelFg, levelBg, colors, isDark),
      borderColor: levelFg.withValues(alpha: 0.28),
      padding: const EdgeInsets.all(AppSpacing.base),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(
                    levelFg,
                    Color.lerp(levelFg, Colors.black, 0.16)!,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.sm + 2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      iName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      iPurpose,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.brand,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              JCRiskBadge(
                level: _mappedLevel,
                customLabel: JCDomainL10n.safetyShort(context, _mappedLevel),
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            iExpl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: colors.primaryText),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: levelBg.withValues(alpha: isDark ? 0.35 : 0.72),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    ingredient.allergenTags.isNotEmpty
                        ? '${l10n.allergensPrefix}: $allergens'
                        : '${l10n.sourcePrefix}: $iSource',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  size: 16,
                  color: levelFg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

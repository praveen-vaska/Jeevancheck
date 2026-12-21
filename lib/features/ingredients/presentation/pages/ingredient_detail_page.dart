import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_risk_widgets.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../mock_data/mock_products.dart';
import '../../../../shared/models/analysis_models.dart';
import '../../../../shared/models/product_models.dart';

class IngredientDetailPage extends StatelessWidget {
  const IngredientDetailPage({super.key, required this.ingredientId});

  final String ingredientId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    final ingredient = MockIngredients.byId[ingredientId] ??
        MockIngredients.byId.values.firstWhere(
          (e) => e.name.toLowerCase() == ingredientId.toLowerCase(),
          orElse: () => MockIngredients.byId.values.first,
        );

    final relatedProducts = MockProducts.all
        .where((p) => p.ingredientIds.contains(ingredient.id))
        .toList();
    final categories = relatedProducts
        .map((p) => JCDomainL10n.category(context, p.category))
        .toSet()
        .toList();

    final mappedLevel = switch (ingredient.concernLevel) {
      IngredientConcernLevel.low => SafetyLevel.safe,
      IngredientConcernLevel.moderate => SafetyLevel.caution,
      IngredientConcernLevel.elevated => SafetyLevel.highConcern,
    };

    final iName = JCDomainL10n.ingredientName(context, ingredient);
    final iPurpose = JCDomainL10n.ingredientPurpose(context, ingredient);
    final iExpl = JCDomainL10n.ingredientExplanation(context, ingredient);
    final iConcerns = JCDomainL10n.ingredientConcerns(context, ingredient);
    final iGuidance = JCDomainL10n.ingredientGuidance(context, ingredient);
    final iSource = JCDomainL10n.ingredientSource(context, ingredient);
    final allergens = ingredient.allergenTags
        .map((a) => JCDomainL10n.allergen(context, a))
        .join(', ');

    return Scaffold(
      appBar: JCCustomAppBar(
        title: iName,
        subtitle: iPurpose,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: ResponsiveConstrainedContainer(
                maxWidth: Breakpoints.readingMaxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              JCRiskBadge(
                                level: mappedLevel,
                                customLabel: JCDomainL10n.ingredientConcern(
                                  context,
                                  ingredient.concernLevel,
                                ),
                              ),
                              const Spacer(),
                              if (ingredient.allergenTags.isNotEmpty)
                                Chip(
                                  avatar: Icon(
                                    LucideIcons.triangleAlert,
                                    size: 14,
                                    color: colors.critical,
                                  ),
                                  label: Text(
                                    '${l10n.allergenPrefix}: $allergens',
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(iName, style: textTheme.headlineMedium),
                          const SizedBox(height: 6),
                          Text(iExpl, style: textTheme.bodyLarge),
                          if (ingredient.aliases.isNotEmpty &&
                              JCDomainL10n.langCode(context) == 'en') ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.commonNamesAliasesTitle,
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final alias in ingredient.aliases)
                                  Chip(label: Text(alias)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.purposeCommonCategoriesTitle,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '${l10n.purposePrefix}: $iPurpose',
                            style: textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${l10n.commonCategoriesPrefix}: ${categories.isEmpty ? l10n.defaultCategoriesFallback : categories.join(', ')}',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.potentialConsiderationsTitle,
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final concern in iConcerns)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    LucideIcons.dot,
                                    size: 18,
                                    color: colors.brand,
                                  ),
                                  Expanded(
                                    child: Text(
                                      concern,
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (iGuidance.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              iGuidance,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.primaryText,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: colors.subtleSurface,
                              borderRadius: AppRadius.mdAll,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.sourcesUncertaintyTitle,
                                  style: textTheme.labelLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.sourcesUncertaintyBody(iSource),
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (relatedProducts.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      JCSectionHeader(title: l10n.productsContainingThisTitle),
                      const SizedBox(height: AppSpacing.sm),
                      for (final prod in relatedProducts.take(4)) ...[
                        AppCard(
                          onTap: () =>
                              context.push('/analysis/result/${prod.id}'),
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      JCDomainL10n.productName(context, prod),
                                      style: textTheme.titleSmall,
                                    ),
                                    Text(
                                      '${JCDomainL10n.productBrand(context, prod)} • ${JCDomainL10n.category(context, prod.category)}',
                                      style: textTheme.bodySmall,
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
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

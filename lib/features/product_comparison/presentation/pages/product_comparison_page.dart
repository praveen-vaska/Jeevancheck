import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_buttons.dart';
import '../../../../core/widgets/jc_cards.dart';
import '../../../../core/widgets/jc_feedback.dart';
import '../../../../core/widgets/jc_product_image.dart';
import '../../../../core/widgets/jc_risk_widgets.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../mock_data/mock_products.dart';
import '../../../../shared/models/product_models.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../bloc/comparison_cubit.dart';

class ProductComparisonPage extends StatefulWidget {
  const ProductComparisonPage({super.key, this.initialProductId});

  final String? initialProductId;

  @override
  State<ProductComparisonPage> createState() => _ProductComparisonPageState();
}

class _ProductComparisonPageState extends State<ProductComparisonPage> {
  @override
  void initState() {
    super.initState();
    final profile = context.read<HealthProfileBloc>().state.profile;
    final cubit = context.read<ComparisonCubit>();
    if (widget.initialProductId != null &&
        widget.initialProductId!.isNotEmpty) {
      cubit.addProduct(widget.initialProductId!, profile);
    } else {
      cubit.buildComparison(profile);
    }
  }

  Future<void> _showProductPicker(BuildContext context) async {
    final profile = context.read<HealthProfileBloc>().state.profile;
    final currentIds = context.read<ComparisonCubit>().state.selectedIds;
    final picked = await showJCBottomSheet<Product>(
      context,
      title: 'Add Product to Compare (Max 3)',
      child: Column(
        children: [
          for (final product in MockProducts.all)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: JCProductImage(product: product, width: 44, height: 44),
              title: Text(JCDomainL10n.productName(context, product)),
              subtitle: Text(
                '${JCDomainL10n.productBrand(context, product)} • ${JCDomainL10n.category(context, product.category)}',
              ),
              trailing: currentIds.contains(product.id)
                  ? const Icon(LucideIcons.check)
                  : const Icon(LucideIcons.plus),
              onTap: () => Navigator.of(context).pop(product),
            ),
        ],
      ),
    );
    if (picked != null && context.mounted) {
      context.read<ComparisonCubit>().addProduct(picked.id, profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final profile = context.select((HealthProfileBloc b) => b.state.profile);

    return Scaffold(
      appBar: JCCustomAppBar(
        title: l10n.compareProductsTitle,
        subtitle: l10n.nutritionDashboard,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: JCPrimaryButton(
              label: l10n.compareLabel,
              icon: LucideIcons.plus,
              onPressed: () => _showProductPicker(context),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<ComparisonCubit, ComparisonState>(
          builder: (context, state) {
            if (state.entries.isEmpty) {
              return JCEmptyState(
                title: l10n.compareProductsTitle,
                description: l10n.comparisonFooterNote,
                actionLabel: l10n.compareLabel,
                onAction: () => _showProductPicker(context),
              );
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: ResponsiveConstrainedContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final entry in state.entries)
                              InputChip(
                                label: Text(
                                  JCDomainL10n.productName(
                                    context,
                                    entry.product,
                                  ),
                                ),
                                onDeleted: state.entries.length > 1
                                    ? () => context
                                          .read<ComparisonCubit>()
                                          .removeProduct(
                                            entry.product.id,
                                            profile,
                                          )
                                    : null,
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        ResponsiveLayout(
                          builder: (context, sizeClass, _) {
                            if (sizeClass == WindowSizeClass.compact) {
                              return Column(
                                children: [
                                  for (
                                    int i = 0;
                                    i < state.entries.length;
                                    i++
                                  ) ...[
                                    _ComparisonColumnCard(
                                      entry: state.entries[i],
                                      onViewFull: () => context.push(
                                        '/product/${state.entries[i].product.id}',
                                      ),
                                    ),
                                    if (i < state.entries.length - 1)
                                      const SizedBox(height: AppSpacing.base),
                                  ],
                                ],
                              );
                            }

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (
                                  int i = 0;
                                  i < state.entries.length;
                                  i++
                                ) ...[
                                  Expanded(
                                    child: _ComparisonColumnCard(
                                      entry: state.entries[i],
                                      onViewFull: () => context.push(
                                        '/product/${state.entries[i].product.id}',
                                      ),
                                    ),
                                  ),
                                  if (i < state.entries.length - 1)
                                    const SizedBox(width: AppSpacing.base),
                                ],
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.subtleSurface,
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: Text(
                            l10n.comparisonFooterNote,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ComparisonColumnCard extends StatelessWidget {
  const _ComparisonColumnCard({required this.entry, required this.onViewFull});

  final ComparisonEntry entry;
  final VoidCallback onViewFull;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final p = entry.product;
    final a = entry.analysis;
    final n = p.nutrition;
    final serving = JCDomainL10n.servingSize(context, p);
    final missing = JCDomainL10n.productMissing(context, p);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              JCProductImage(product: p, width: 64, height: 64),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      JCDomainL10n.productName(context, p),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      '${JCDomainL10n.productBrand(context, p)} • ${JCDomainL10n.category(context, p.category)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs + 2,
            runSpacing: AppSpacing.xs + 2,
            children: [
              JCRiskBadge(level: a.general.level),
              if (a.personalized.hasAlerts)
                JCRiskBadge(
                  level: a.personalized.level,
                  customLabel: l10n.profileNoteBadge,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          _metricRow(
            context,
            l10n.clarityIndexDemo,
            '${a.general.clarityScore} / 100',
          ),
          _metricRow(
            context,
            l10n.servingSizeLabel,
            serving ?? l10n.notApplicable,
          ),
          _metricRow(
            context,
            l10n.nutritionSugar,
            n?.sugarPerServingG != null
                ? '${n!.sugarPerServingG}${l10n.gramsUnit} / ${n.sugarPer100G ?? '-'}${l10n.gramsUnit} (100${l10n.gramsUnit})'
                : l10n.notDetected,
          ),
          _metricRow(
            context,
            l10n.nutritionSalt,
            n?.sodiumPerServingMg != null
                ? '${n!.sodiumPerServingMg?.round()} ${l10n.mgUnit}'
                : l10n.notDetected,
          ),
          _metricRow(
            context,
            l10n.saturatedFatShort,
            n?.saturatedFatPerServingG != null
                ? '${n!.saturatedFatPerServingG} ${l10n.gramsUnit}'
                : l10n.notDetected,
          ),
          _metricRow(
            context,
            l10n.additivesListed,
            p.additives.isEmpty ? l10n.noneListed : p.additives.join(', '),
          ),
          _metricRow(
            context,
            l10n.personalizedNotes,
            a.personalized.findings.isEmpty
                ? l10n.noProfileConflicts
                : a.personalized.findings
                      .map(
                        (f) => JCDomainL10n.findingTitle(
                          context,
                          f,
                          product: p,
                          ingredients: MockIngredients.resolve(p.ingredientIds),
                        ),
                      )
                      .join('; '),
          ),
          _metricRow(
            context,
            l10n.dataSourceLabel,
            '${JCDomainL10n.verificationLabel(context, p.verificationStatus)} (${(p.ocrConfidence * 100).round()}%)',
          ),
          if (missing.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.infoContainer,
                borderRadius: AppRadius.smAll,
              ),
              child: Text(
                '${l10n.missingPrefix}: ${missing.join(', ')}',
                style: textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          JCSecondaryButton(
            label: l10n.viewFullAnalysis,
            expand: true,
            onPressed: onViewFull,
          ),
        ],
      ),
    );
  }

  Widget _metricRow(BuildContext context, String label, String value) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: textTheme.bodySmall?.copyWith(color: colors.secondaryText),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: textTheme.bodySmall?.copyWith(
                color: colors.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/voice_quick_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../shared/models/product_models.dart';
import '../../../analysis/domain/product_risk_engine.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../history/presentation/bloc/history_bloc.dart';
import '../../../products/presentation/bloc/product_bloc.dart';

class SavedProductsPage extends StatefulWidget {
  const SavedProductsPage({super.key});

  @override
  State<SavedProductsPage> createState() => _SavedProductsPageState();
}

class _SavedProductsPageState extends State<SavedProductsPage> {
  final TextEditingController _searchController = TextEditingController();
  static const _riskEngine = ProductRiskEngine();
  String _query = '';
  ProductCategory? _categoryFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(ProductCategory category) {
    return switch (category) {
      ProductCategory.food => LucideIcons.utensils,
      ProductCategory.beverages => LucideIcons.cupSoda,
      ProductCategory.medicines => LucideIcons.pill,
      ProductCategory.cosmetics => LucideIcons.sparkles,
      ProductCategory.personalCare => LucideIcons.heartHandshake,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final profile = context.select((HealthProfileBloc b) => b.state.profile);
    final historyEntries = context.select((HistoryBloc b) => b.state.entries);

    return Scaffold(
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, productState) {
          final saved = productState.savedProducts.where((p) {
            if (_categoryFilter != null && p.category != _categoryFilter) {
              return false;
            }
            if (_query.trim().isEmpty) return true;
            final q = _query.trim().toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                JCDomainL10n.productName(context, p)
                    .toLowerCase()
                    .contains(q) ||
                p.brand.toLowerCase().contains(q) ||
                p.category.label.toLowerCase().contains(q);
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JCFullBleedArchHeader(
                      gradient: JCGradients.appArch(
                        colors,
                        Theme.of(context).brightness == Brightness.dark,
                      ),
                      archDepth: 18,
                      bottomPadding: 14,
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              LucideIcons.bookmarkCheck,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.savedProducts,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${saved.length}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colors.heroStart,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            onPressed: () => context.push('/product/compare'),
                            icon: const Icon(
                              LucideIcons.gitCompareArrows,
                              size: 16,
                            ),
                            label: Text(l10n.compareLabel),
                          ),
                        ],
                      ),
                    ),
                    ResponsiveConstrainedContainer(
                      padding: EdgeInsets.fromLTRB(
                        pagePad.left,
                        AppSpacing.md + 4,
                        pagePad.right,
                        104 + bottomInset,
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
                                avatar: Icon(
                                  LucideIcons.layoutGrid,
                                  size: 15,
                                  color: _categoryFilter == null
                                      ? colors.brand
                                      : colors.secondaryText,
                                ),
                                label: Text(l10n.filterAll),
                                selected: _categoryFilter == null,
                                onSelected: (_) =>
                                    setState(() => _categoryFilter = null),
                              ),
                              const SizedBox(width: 8),
                              for (final cat in ProductCategory.values) ...[
                                FilterChip(
                                  avatar: Icon(
                                    _categoryIcon(cat),
                                    size: 15,
                                    color: _categoryFilter == cat
                                        ? colors.brand
                                        : colors.secondaryText,
                                  ),
                                  label: Text(JCDomainL10n.category(context, cat)),
                                  selected: _categoryFilter == cat,
                                  onSelected: (_) =>
                                      setState(() => _categoryFilter = cat),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),
                        if (saved.isEmpty)
                          JCEmptyState(
                            title: l10n.noItemsFound,
                            description: l10n.homeHeroDescription,
                            actionLabel: l10n.scanNowCta,
                            onAction: () => context.go('/scanner'),
                          )
                        else
                          ResponsiveWrapGrid(
                            compactColumns: 1,
                            mediumColumns: 2,
                            expandedColumns: 2,
                            largeColumns: 3,
                            children: [
                              for (final product in saved)
                                Builder(
                                  builder: (context) {
                                    final analysis = _riskEngine.analyze(
                                      product: product,
                                      resolvedIngredients:
                                          MockIngredients.resolve(
                                        product.ingredientIds,
                                      ),
                                      profile: profile,
                                    );
                                    final latestHistory = historyEntries
                                        .where((h) => h.productId == product.id)
                                        .firstOrNull;
                                    final dateLabel = latestHistory != null
                                        ? '${l10n.analyzedPrefix} ${JCDomainL10n.localizedRelativeDate(context, latestHistory.scannedAt)}'
                                        : '${l10n.updatedPrefix} ${JCDomainL10n.localizedShortDate(context, product.lastUpdated)}';

                                    return JCProductCard(
                                      product: product,
                                      level: analysis.overallDisplayLevel,
                                      hasPersonalizedAlert:
                                          analysis.personalized.hasAlerts,
                                      isSaved: true,
                                      heroTagPrefix: 'saved',
                                      subtitleNote: dateLabel,
                                      onSpeak: () =>
                                          JCVoiceQuickHelper.speakProduct(
                                        context,
                                        product: product,
                                        profile: profile,
                                        analysis: analysis,
                                      ),
                                      onToggleSave: () => context
                                          .read<ProductBloc>()
                                          .add(ProductSaveToggled(product.id)),
                                      onTap: () => context.push(
                                        '/analysis/result/${product.id}',
                                      ),
                                    );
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
          );
        },
      ),
    );
  }
}

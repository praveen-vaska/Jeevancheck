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
import '../../domain/product_repository.dart';
import '../bloc/product_bloc.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final TextEditingController _searchController = TextEditingController();
  static const _riskEngine = ProductRiskEngine();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ProductBloc>();
    if (bloc.state.allProducts.isEmpty) {
      bloc.add(const ProductsLoaded());
    }
  }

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
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final profile = context.select((HealthProfileBloc b) => b.state.profile);

    return Scaffold(
      body: BlocConsumer<ProductBloc, ProductState>(
        listenWhen: (prev, curr) =>
            curr.actionMessage != null &&
            prev.actionMessage != curr.actionMessage,
        listener: (context, state) {
          if (state.actionMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.actionMessage!)));
          }
        },
        builder: (context, state) {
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
                              LucideIcons.compass,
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
                                  context.l10n.exploreTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${state.filteredProducts.length} ${context.l10n.itemsCountSuffix}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: Colors.white.withValues(alpha: 0.88),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: colors.brandDeep,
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
                            label: Text(context.l10n.compareLabel),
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
                            hintText: context.l10n.searchHint,
                            onChanged: (q) => context.read<ProductBloc>().add(
                              ProductSearchChanged(q),
                            ),
                            onClear: () {
                              _searchController.clear();
                              context.read<ProductBloc>().add(
                                const ProductSearchChanged(''),
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                FilterChip(
                                  avatar: Icon(
                                    LucideIcons.layoutGrid,
                                    size: 15,
                                    color: state.selectedCategory == null
                                        ? colors.brand
                                        : colors.secondaryText,
                                  ),
                                  label: Text(context.l10n.filterAll),
                                  selected: state.selectedCategory == null,
                                  onSelected: (_) => context
                                      .read<ProductBloc>()
                                      .add(const ProductCategorySelected(null)),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                for (final cat in ProductCategory.values) ...[
                                  FilterChip(
                                    avatar: Icon(
                                      _categoryIcon(cat),
                                      size: 15,
                                      color: state.selectedCategory == cat
                                          ? colors.brand
                                          : colors.secondaryText,
                                    ),
                                    label: Text(
                                      JCDomainL10n.category(context, cat),
                                    ),
                                    selected: state.selectedCategory == cat,
                                    onSelected: (_) => context
                                        .read<ProductBloc>()
                                        .add(ProductCategorySelected(cat)),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${state.filteredProducts.length} ${context.l10n.itemsCountSuffix}',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              DropdownButton<ProductSortOption>(
                                value: state.sortOption,
                                underline: const SizedBox.shrink(),
                                borderRadius: AppRadius.mdAll,
                                items: [
                                  for (final option in ProductSortOption.values)
                                    DropdownMenuItem(
                                      value: option,
                                      child: Text(
                                        JCDomainL10n.sortOption(
                                          context,
                                          option,
                                        ),
                                        style: textTheme.labelLarge,
                                      ),
                                    ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    context.read<ProductBloc>().add(
                                      ProductSortChanged(value),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          if (state.isLoading)
                            const Column(
                              children: [
                                JCSkeletonLoader(height: 100),
                                SizedBox(height: 12),
                                JCSkeletonLoader(height: 100),
                              ],
                            )
                          else if (state.filteredProducts.isEmpty)
                            JCEmptyState(
                              title: context.l10n.noMatchingItems,
                              description: context.l10n.noMatchingItemsSub,
                              actionLabel: context.l10n.resetFilterLabel,
                              onAction: () {
                                _searchController.clear();
                                context.read<ProductBloc>()
                                  ..add(const ProductSearchChanged(''))
                                  ..add(const ProductCategorySelected(null));
                              },
                            )
                          else
                            ResponsiveWrapGrid(
                              compactColumns: 1,
                              mediumColumns: 2,
                              expandedColumns: 2,
                              largeColumns: 3,
                              children: [
                                for (final product in state.filteredProducts)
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
                                      return JCProductCard(
                                        product: product,
                                        level: analysis.general.level,
                                        hasPersonalizedAlert:
                                            analysis.personalized.hasAlerts,
                                        isSaved: state.savedIds.contains(
                                          product.id,
                                        ),
                                        heroTagPrefix: 'explore',
                                        onSpeak: () =>
                                            JCVoiceQuickHelper.speakProduct(
                                              context,
                                              product: product,
                                              profile: profile,
                                              analysis: analysis,
                                            ),
                                        onToggleSave: () =>
                                            context.read<ProductBloc>().add(
                                              ProductSaveToggled(product.id),
                                            ),
                                        onTap: () => context.push(
                                          '/product/${product.id}',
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

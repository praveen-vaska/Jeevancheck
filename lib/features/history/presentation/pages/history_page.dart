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
import '../../../../mock_data/mock_products.dart';
import '../../../../shared/models/analysis_models.dart';
import '../../../../shared/models/product_models.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../domain/history_repository.dart';
import '../bloc/history_bloc.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, this.initialSavedTab = false});

  final bool initialSavedTab;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(const HistoryLoaded());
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

  Future<void> _openFilterSheet(BuildContext context, HistoryState state) {
    final bloc = context.read<HistoryBloc>();
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) {
        final colors = sheetCtx.jcColors;
        final textTheme = Theme.of(sheetCtx).textTheme;
        return BlocBuilder<HistoryBloc, HistoryState>(
          bloc: bloc,
          builder: (sheetCtx, current) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.base,
                  0,
                  AppSpacing.base,
                  AppSpacing.lg,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          LucideIcons.slidersHorizontal,
                          size: 18,
                          color: colors.brand,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            JCDomainL10n.historySortOrder(
                              sheetCtx,
                              current.sortOrder,
                            ),
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            bloc.add(
                              const HistoryDateFilterChanged(
                                HistoryDateFilter.all,
                              ),
                            );
                            bloc.add(
                              const HistorySortOrderChanged(
                                HistorySortOrder.newestFirst,
                              ),
                            );
                            bloc.add(
                              const HistoryAssessmentFilterChanged(null),
                            );
                          },
                          child: Text(sheetCtx.l10n.resetFilterLabel),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final order in HistorySortOrder.values)
                          ChoiceChip(
                            label: Text(
                              JCDomainL10n.historySortOrder(sheetCtx, order),
                            ),
                            selected: current.sortOrder == order,
                            onSelected: (_) =>
                                bloc.add(HistorySortOrderChanged(order)),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final df in HistoryDateFilter.values)
                          ChoiceChip(
                            label: Text(
                              JCDomainL10n.historyDateFilter(sheetCtx, df),
                            ),
                            selected: current.dateFilter == df,
                            onSelected: (_) =>
                                bloc.add(HistoryDateFilterChanged(df)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final pagePad = context.adaptivePagePadding;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final profile = context.select((HealthProfileBloc b) => b.state.profile);
    final savedIds = context.select<ProductBloc, Set<String>>(
      (b) => b.state.savedIds,
    );

    return Scaffold(
      body: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          final entries = state.pagedEntries;
          final safeCount = state.entries
              .where((e) => e.generalLevel == SafetyLevel.safe)
              .length;
          final cautionCount = state.entries
              .where((e) => e.generalLevel == SafetyLevel.caution)
              .length;
          final alertCount = state.entries
              .where(
                (e) =>
                    e.generalLevel == SafetyLevel.highConcern ||
                    e.generalLevel == SafetyLevel.critical,
              )
              .length;
          final hasModalFilter =
              state.dateFilter != HistoryDateFilter.all ||
              state.sortOrder != HistorySortOrder.newestFirst;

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.historyTitle,
                                      style: textTheme.headlineSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${state.filteredEntries.length} ${l10n.scansCountSuffix}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.88,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  IconButton.filledTonal(
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(
                                        alpha: 0.18,
                                      ),
                                      foregroundColor: Colors.white,
                                    ),
                                    tooltip: JCDomainL10n.historySortOrder(
                                      context,
                                      state.sortOrder,
                                    ),
                                    onPressed: () =>
                                        _openFilterSheet(context, state),
                                    icon: const Icon(
                                      LucideIcons.slidersHorizontal,
                                      size: 18,
                                    ),
                                  ),
                                  if (hasModalFilter)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: Container(
                                        width: 9,
                                        height: 9,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFFD166),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (state.entries.isNotEmpty) ...[
                                const SizedBox(width: 6),
                                IconButton.filledTonal(
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.18,
                                    ),
                                    foregroundColor: Colors.white,
                                  ),
                                  tooltip: l10n.clearHistory,
                                  onPressed: () async {
                                    final confirm =
                                        await showJCConfirmationDialog(
                                          context,
                                          title: l10n.clearHistoryConfirmTitle,
                                          message:
                                              l10n.clearLocalDataConfirmMsg,
                                          confirmLabel: l10n.clearAllConfirmBtn,
                                          isDestructive: true,
                                        );
                                    if (confirm && context.mounted) {
                                      context.read<HistoryBloc>().add(
                                        const HistoryAllCleared(),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    LucideIcons.trash2,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: _TrafficStatPill(
                                  count: safeCount,
                                  label: JCDomainL10n.safetyShort(
                                    context,
                                    SafetyLevel.safe,
                                  ),
                                  icon: LucideIcons.shieldCheck,
                                  dotColor: const Color(0xFF7CE8A5),
                                  selected:
                                      state.assessmentFilter ==
                                      SafetyLevel.safe,
                                  onTap: () => context.read<HistoryBloc>().add(
                                    HistoryAssessmentFilterChanged(
                                      state.assessmentFilter == SafetyLevel.safe
                                          ? null
                                          : SafetyLevel.safe,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _TrafficStatPill(
                                  count: cautionCount,
                                  label: JCDomainL10n.safetyShort(
                                    context,
                                    SafetyLevel.caution,
                                  ),
                                  icon: LucideIcons.triangleAlert,
                                  dotColor: const Color(0xFFFFD166),
                                  selected:
                                      state.assessmentFilter ==
                                      SafetyLevel.caution,
                                  onTap: () => context.read<HistoryBloc>().add(
                                    HistoryAssessmentFilterChanged(
                                      state.assessmentFilter ==
                                              SafetyLevel.caution
                                          ? null
                                          : SafetyLevel.caution,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _TrafficStatPill(
                                  count: alertCount,
                                  label: JCDomainL10n.safetyShort(
                                    context,
                                    SafetyLevel.highConcern,
                                  ),
                                  icon: LucideIcons.shieldAlert,
                                  dotColor: const Color(0xFFFF8A8A),
                                  selected:
                                      state.assessmentFilter ==
                                      SafetyLevel.highConcern,
                                  onTap: () => context.read<HistoryBloc>().add(
                                    HistoryAssessmentFilterChanged(
                                      state.assessmentFilter ==
                                              SafetyLevel.highConcern
                                          ? null
                                          : SafetyLevel.highConcern,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
                            onChanged: (q) => context.read<HistoryBloc>().add(
                              HistorySearchChanged(q),
                            ),
                            onClear: () {
                              _searchController.clear();
                              context.read<HistoryBloc>().add(
                                const HistorySearchChanged(''),
                              );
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
                                    color: state.categoryFilter == null
                                        ? colors.brand
                                        : colors.secondaryText,
                                  ),
                                  label: Text(l10n.filterAll),
                                  selected: state.categoryFilter == null,
                                  onSelected: (_) =>
                                      context.read<HistoryBloc>().add(
                                        const HistoryCategoryFilterChanged(
                                          null,
                                        ),
                                      ),
                                ),
                                const SizedBox(width: 6),
                                for (final cat in ProductCategory.values) ...[
                                  FilterChip(
                                    avatar: Icon(
                                      _categoryIcon(cat),
                                      size: 15,
                                      color: state.categoryFilter == cat
                                          ? colors.brand
                                          : colors.secondaryText,
                                    ),
                                    label: Text(
                                      JCDomainL10n.category(context, cat),
                                    ),
                                    selected: state.categoryFilter == cat,
                                    onSelected: (_) => context
                                        .read<HistoryBloc>()
                                        .add(HistoryCategoryFilterChanged(cat)),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (state.isLoading)
                            const JCSkeletonLoader(height: 110)
                          else if (entries.isEmpty)
                            JCEmptyState(
                              title: l10n.noItemsFound,
                              description: l10n.homeHeroDescription,
                              actionLabel: l10n.scanNowCta,
                              onAction: () => context.go('/scanner'),
                            )
                          else ...[
                            ResponsiveWrapGrid(
                              compactColumns: 1,
                              mediumColumns: 2,
                              expandedColumns: 2,
                              largeColumns: 3,
                              children: [
                                for (final entry in entries)
                                  if (MockProducts.findById(entry.productId)
                                      case final prod?)
                                    JCProductCard(
                                      product: prod,
                                      level: entry.generalLevel,
                                      hasPersonalizedAlert:
                                          entry.hasPersonalizedAlert,
                                      isSaved: savedIds.contains(prod.id),
                                      heroTagPrefix: 'hist',
                                      subtitleNote:
                                          JCDomainL10n.localizedRelativeDate(
                                            context,
                                            entry.scannedAt,
                                          ),
                                      onSpeak: () =>
                                          JCVoiceQuickHelper.speakProduct(
                                            context,
                                            product: prod,
                                            profile: profile,
                                          ),
                                      trailingAction: IconButton(
                                        tooltip: l10n.clearAllConfirmBtn,
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 34,
                                          minHeight: 34,
                                        ),
                                        icon: const Icon(
                                          LucideIcons.trash2,
                                          size: 18,
                                        ),
                                        onPressed: () => context
                                            .read<HistoryBloc>()
                                            .add(HistoryEntryDeleted(entry.id)),
                                      ),
                                      onTap: () =>
                                          context.push('/history/${prod.id}'),
                                    ),
                              ],
                            ),
                            if (state.hasMore) ...[
                              const SizedBox(height: AppSpacing.md),
                              Center(
                                child: JCSecondaryButton(
                                  label: l10n.loadMoreBtn,
                                  icon: LucideIcons.chevronDown,
                                  onPressed: () => context
                                      .read<HistoryBloc>()
                                      .add(const HistoryLoadMoreRequested()),
                                ),
                              ),
                            ],
                          ],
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

class _TrafficStatPill extends StatelessWidget {
  const _TrafficStatPill({
    required this.count,
    required this.label,
    required this.icon,
    required this.dotColor,
    required this.selected,
    required this.onTap,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color dotColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? Colors.white.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? dotColor : Colors.white.withValues(alpha: 0.22),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: dotColor),
                const SizedBox(width: 4),
                Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/localization/jc_domain_l10n.dart';
import '../../../../app/localization/l10n_ext.dart';
import '../../../../core/animations/animation_config.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/services/voice_quick_helper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/jc_illustrations.dart';
import '../../../../core/widgets/jc_ui_components.dart';
import '../../../../mock_data/mock_ingredients.dart';
import '../../../../mock_data/mock_products.dart';
import '../../../../shared/models/health_profile.dart';
import '../../../../shared/models/product_models.dart';
import '../../../analysis/domain/product_risk_engine.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../health_profile/presentation/bloc/health_profile_bloc.dart';
import '../../../notifications/presentation/bloc/notification_bloc.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey _headerKey = GlobalKey();
  double? _measuredHeaderHeight;
  static const _riskEngine = ProductRiskEngine();

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeDashboardLoaded());
  }

  void _syncHeaderHeight() {
    final ctx = _headerKey.currentContext;
    final box = ctx?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize && mounted) {
      final h = box.size.height;
      if (_measuredHeaderHeight == null || (h - _measuredHeaderHeight!).abs() > 0.5) {
        setState(() => _measuredHeaderHeight = h);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _wishLabel(BuildContext context) {
    final hour = DateTime.now().hour;
    final l10n = context.l10n;
    if (hour < 12) return l10n.wishMorning;
    if (hour < 17) return l10n.wishAfternoon;
    return l10n.wishEvening;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = context.select<SettingsBloc, bool>(
      (b) => b.state.settings.reducedMotion,
    );
    final userName = context.select<AuthBloc, String>(
      (b) => b.state.user?.name ?? 'Explorer',
    );
    final profile = context.select((HealthProfileBloc b) => b.state.profile);
    final unreadAlerts = context.select<NotificationBloc, int>(
      (b) => b.state.unreadCount,
    );
    final productState = context.watch<ProductBloc>().state;
    final savedIds = productState.savedIds;

    final pagePad = context.adaptivePagePadding;
    final topInset = MediaQuery.paddingOf(context).top;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final fontScale = MediaQuery.textScalerOf(context).scale(1.0);
    final fallbackHeight =
        topInset + 178.0 + ((fontScale - 1.0).clamp(0.0, 0.8) * 26);
    final topClearance = (_measuredHeaderHeight ?? fallbackHeight) + AppSpacing.md;

    WidgetsBinding.instance.addPostFrameCallback((_) => _syncHeaderHeight());

    return Scaffold(
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          final pinnedTopBar = KeyedSubtree(
            key: _headerKey,
            child: JCFullBleedArchHeader(
              gradient: JCGradients.appArch(
                colors,
                Theme.of(context).brightness == Brightness.dark,
              ),
              archDepth: 20,
              bottomPadding: 14,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(
                    context,
                    userName: userName,
                    unreadAlerts: unreadAlerts,
                    colors: colors,
                    textTheme: textTheme,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  JCSearchBar(
                    controller: _searchController,
                    hintText: context.l10n.searchHint,
                    onChanged: (q) =>
                        context.read<HomeBloc>().add(HomeSearchQueryUpdated(q)),
                    onClear: () {
                      _searchController.clear();
                      context.read<HomeBloc>().add(
                        const HomeSearchQueryUpdated(''),
                      );
                    },
                    trailing: IconButton(
                      tooltip: context.l10n.scanAProduct,
                      icon: Icon(
                        LucideIcons.scanLine,
                        size: 20,
                        color: colors.brand,
                      ),
                      onPressed: () => context.go('/scanner'),
                    ),
                  ),
                ],
              ),
            ),
          );

          if (state.isLoading && state.featuredProducts.isEmpty) {
            return Stack(
              children: [
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    pagePad.left,
                    topClearance,
                    pagePad.right,
                    108 + bottomInset,
                  ),
                  children: const [
                    JCSkeletonLoader(height: 150),
                    SizedBox(height: 16),
                    JCSkeletonLoader(height: 110),
                  ],
                ),
                Positioned(top: 0, left: 0, right: 0, child: pinnedTopBar),
              ],
            );
          }

          return Stack(
            children: [
              Positioned.fill(
                child: RefreshIndicator(
                  edgeOffset: topClearance,
                  onRefresh: () async {
                    context.read<HomeBloc>().add(const HomeDashboardLoaded());
                  },
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: ResponsiveConstrainedContainer(
                          padding: EdgeInsets.fromLTRB(
                            pagePad.left,
                            topClearance,
                            pagePad.right,
                            104 + bottomInset,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (state.searchQuery.trim().isNotEmpty) ...[
                                _buildSearchResults(
                                  context,
                                  results: state.searchResults,
                                  profile: profile,
                                  savedIds: savedIds,
                                ),
                              ] else ...[
                                ResponsiveLayout(
                                  builder: (context, sizeClass, _) {
                                    final splitColumns =
                                        sizeClass == WindowSizeClass.expanded ||
                                        sizeClass ==
                                            WindowSizeClass.largeDesktop ||
                                        sizeClass == WindowSizeClass.extraLarge;

                                    if (splitColumns) {
                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            flex: 7,
                                            child: _buildMainColumn(
                                              context,
                                              state: state,
                                              profile: profile,
                                              productState: productState,
                                              reduceMotion: reduceMotion,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.xl),
                                          Expanded(
                                            flex: 4,
                                            child: _buildSideColumn(
                                              context,
                                              state: state,
                                              profile: profile,
                                              savedCount: savedIds.length,
                                              reduceMotion: reduceMotion,
                                            ),
                                          ),
                                        ],
                                      );
                                    }

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildHeroCard(
                                          context,
                                          reduceMotion: reduceMotion,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        _buildQuickActions(
                                          context,
                                          reduceMotion: reduceMotion,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        _buildHealthAwarenessCard(
                                          context,
                                          profile: profile,
                                          colors: colors,
                                          textTheme: textTheme,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        _buildRecentScansSection(
                                          context,
                                          state: state,
                                          savedIds: savedIds,
                                          maxItems: 3,
                                        ),
                                        const SizedBox(height: AppSpacing.lg),
                                        _buildPopularIngredientsSection(
                                          context,
                                          colors: colors,
                                          textTheme: textTheme,
                                        ),
                                        if (productState
                                            .savedProducts
                                            .isNotEmpty) ...[
                                          const SizedBox(height: AppSpacing.lg),
                                          _buildSavedPreviewSection(
                                            context,
                                            productState: productState,
                                            profile: profile,
                                          ),
                                        ],
                                      ],
                                    );
                                  },
                                ),
                              ],
                              const SizedBox(height: AppSpacing.lg),
                              JCDisclaimerBanner(
                                shortTitle: context.l10n.medicalDisclaimerShort,
                                text: context.l10n.medicalDisclaimerFull,
                              ),
                              const SizedBox(height: AppSpacing.base),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(top: 0, left: 0, right: 0, child: pinnedTopBar),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context, {
    required String userName,
    required int unreadAlerts,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final initial = userName.trim().isNotEmpty
        ? userName.trim()[0].toUpperCase()
        : 'J';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Semantics(
          button: true,
          label: context.l10n.navProfile,
          child: InkWell(
            borderRadius: BorderRadius.circular(26),
            onTap: () => context.go('/profile'),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.85),
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Positioned(
                  right: -1,
                  bottom: -1,
                  child: Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7BE07A),
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.brandDeep, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: InkWell(
            borderRadius: AppRadius.mdAll,
            onTap: () => context.go('/profile'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3C65F).withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _wishLabel(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: const Color(0xFFF9DC8B),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        JCIconButton(
          icon: LucideIcons.bell,
          tooltip: context.l10n.notificationsTitle,
          backgroundColor: Colors.white.withValues(alpha: 0.16),
          iconColor: Colors.white,
          badgeCount: unreadAlerts,
          onPressed: () => context.push('/notifications'),
        ),
      ],
    );
  }

  Widget _buildMainColumn(
    BuildContext context, {
    required HomeState state,
    required HealthProfile profile,
    required ProductState productState,
    required bool reduceMotion,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeroCard(context, reduceMotion: reduceMotion),
        const SizedBox(height: AppSpacing.xl),
        _buildQuickActions(context, reduceMotion: reduceMotion),
        const SizedBox(height: AppSpacing.xl),
        _buildRecentScansSection(
          context,
          state: state,
          savedIds: productState.savedIds,
        ),
        const SizedBox(height: AppSpacing.xl),
        _buildPopularIngredientsSection(
          context,
          colors: context.jcColors,
          textTheme: Theme.of(context).textTheme,
        ),
      ],
    );
  }

  Widget _buildSideColumn(
    BuildContext context, {
    required HomeState state,
    required HealthProfile profile,
    required int savedCount,
    required bool reduceMotion,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatsStrip(
          context,
          scansCount: state.recentScans.length,
          savedCount: savedCount,
          catalogCount: state.totalCatalogCount,
          reduceMotion: reduceMotion,
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildHealthAwarenessCard(
          context,
          profile: profile,
          colors: context.jcColors,
          textTheme: Theme.of(context).textTheme,
        ),
        const SizedBox(height: AppSpacing.lg),
        _buildAlertsSection(context, state: state),
      ],
    );
  }

  Widget _buildStatsStrip(
    BuildContext context, {
    required int scansCount,
    required int savedCount,
    required int catalogCount,
    required bool reduceMotion,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JCAnimatedCountUp(
                  value: scansCount,
                  style: textTheme.headlineMedium,
                  reduceMotion: reduceMotion,
                ),
                Text(context.l10n.recentLabel, style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JCAnimatedCountUp(
                  value: savedCount,
                  style: textTheme.headlineMedium,
                  reduceMotion: reduceMotion,
                ),
                Text(context.l10n.savedShortLabel, style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JCAnimatedCountUp(
                  value: catalogCount,
                  style: textTheme.headlineMedium,
                  reduceMotion: reduceMotion,
                ),
                Text(context.l10n.catalogLabel, style: textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context, {required bool reduceMotion}) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return JCStaggeredEntrance(
      index: 0,
      reduceMotion: reduceMotion,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: JCGradients.homeSpotlightCard(colors, isDark),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: colors.accentTeal.withValues(alpha: isDark ? 0.32 : 0.24),
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: colors.brand.withValues(alpha: 0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 460;
            final textCol = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.homeHeroHeadline,
                        style: textTheme.headlineMedium?.copyWith(
                          color: colors.primaryText,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                        ),
                      ),
                    ),
                    if (compact) ...[
                      const SizedBox(width: AppSpacing.sm),
                      JCFloatingBob(
                        distance: 3.5,
                        reduceMotion: reduceMotion,
                        child: JCShimmerSheen(
                          enabled: !reduceMotion,
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  colors.heroStart,
                                  colors.heroEnd,
                                  colors.accentTeal,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: colors.brand
                                            .withValues(alpha: 0.30),
                                        blurRadius: 14,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                            ),
                            child: const Icon(
                              LucideIcons.scanBarcode,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeHeroDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.secondaryText,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm + 2,
                  runSpacing: AppSpacing.sm,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: JCGradients.ctaPrimary(colors, isDark),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isDark
                            ? null
                            : [
                                BoxShadow(
                                  color: colors.brand.withValues(alpha: 0.28),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                      ),
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => context.go('/scanner'),
                        icon: const Icon(LucideIcons.scanLine, size: 18),
                        label: Text(l10n.scanAProduct),
                      ),
                    ),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: colors.surface,
                        foregroundColor: colors.brand,
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        side: BorderSide(
                          color: colors.brand.withValues(alpha: 0.32),
                        ),
                      ),
                      onPressed: () => context.push('/voice-assistant'),
                      icon: const Icon(LucideIcons.mic, size: 18),
                      label: Text(l10n.voiceHelp),
                    ),
                  ],
                ),
              ],
            );

            if (compact) return textCol;
            return Row(
              children: [
                Expanded(flex: 3, child: textCol),
                const SizedBox(width: AppSpacing.lg),
                JCIllustration(
                  type: JCIllustrationType.scannerHero,
                  size: 120,
                  animate: !reduceMotion,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActions(
    BuildContext context, {
    required bool reduceMotion,
  }) {
    final l10n = context.l10n;
    final colors = context.jcColors;
    final actions = [
      (
        title: l10n.scanFood,
        icon: LucideIcons.utensils,
        tint: colors.heroStart,
        tintEnd: colors.heroEnd,
        onTap: () => context.push('/scanner/camera?category=food'),
      ),
      (
        title: l10n.scanMedicine,
        icon: LucideIcons.pill,
        tint: colors.brand,
        tintEnd: colors.accentTeal,
        onTap: () => context.push('/scanner/camera?category=medicines'),
      ),
      (
        title: l10n.scanCosmetics,
        icon: LucideIcons.sparkles,
        tint: colors.brandSecondary,
        tintEnd: colors.accentTeal,
        onTap: () => context.push('/scanner/camera?category=cosmetics'),
      ),
      (
        title: l10n.searchProduct,
        icon: LucideIcons.search,
        tint: colors.brandDeep,
        tintEnd: colors.brandSecondary,
        onTap: () => context.push('/explore'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(title: l10n.quickActionsTitle),
        const SizedBox(height: AppSpacing.md),
        ResponsiveWrapGrid(
          compactColumns: 2,
          mediumColumns: 4,
          expandedColumns: 4,
          largeColumns: 4,
          spacing: AppSpacing.sm + 2,
          runSpacing: AppSpacing.sm + 2,
          children: [
            for (int i = 0; i < actions.length; i++)
              JCStaggeredEntrance(
                index: i + 1,
                reduceMotion: reduceMotion,
                child: _QuickIconTile(
                  title: actions[i].title,
                  icon: actions[i].icon,
                  tint: actions[i].tint,
                  tintEnd: actions[i].tintEnd,
                  onTap: actions[i].onTap,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildHealthAwarenessCard(
    BuildContext context, {
    required HealthProfile profile,
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pct = profile.completionPercentage;
    final tags = <(IconData, String)>[
      if (profile.hasDiabetes) (LucideIcons.candyOff, l10n.conditionDiabetes),
      if (profile.hasHighBloodPressure)
        (LucideIcons.heartPulse, l10n.conditionBp),
      if (profile.isPregnantOrNursing)
        (LucideIcons.baby, l10n.conditionPregnancy),
      if (profile.hasSensitiveSkin) (LucideIcons.sparkles, l10n.conditionSkin),
      for (final a in profile.allergies.take(2))
        (LucideIcons.shieldAlert, JCDomainL10n.allergen(context, a.name)),
      if (profile.dietaryPreference != DietaryPreference.none)
        (
          LucideIcons.leaf,
          JCDomainL10n.diet(context, profile.dietaryPreference),
        ),
    ];

    return AppCard(
      onTap: () => context.push('/profile/health'),
      gradient: JCGradients.healthBanner(colors, isDark),
      borderColor: colors.accentTeal.withValues(alpha: isDark ? 0.30 : 0.22),
      borderRadius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? colors.surface : Colors.white,
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: colors.brand.withValues(alpha: 0.14),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                ),
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    begin: AnimationConfig.reduceMotion(context) ? pct / 100 : 0,
                    end: pct / 100,
                  ),
                  duration: AnimationConfig.effectiveDuration(
                    context,
                    AnimationConfig.hero,
                  ),
                  curve: AnimationConfig.standardCurve,
                  builder: (context, val, _) => Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 46,
                        height: 46,
                        child: CircularProgressIndicator(
                          value: val,
                          strokeWidth: 4.5,
                          backgroundColor: colors.brandMint,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.brand,
                          ),
                        ),
                      ),
                      Text(
                        '${(val * 100).round()}%',
                        style: textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.brand,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.healthAwarenessTitle,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.healthCompleteLabel(pct),
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.brandSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.subtleSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: colors.primaryText,
                ),
              ),
            ],
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final t in tags.take(4))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.subtleSurface.withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(t.$1, size: 13, color: colors.brandSecondary),
                        const SizedBox(width: 5),
                        Text(
                          t.$2,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.primaryText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentScansSection(
    BuildContext context, {
    required HomeState state,
    required Set<String> savedIds,
    int maxItems = 6,
  }) {
    final l10n = context.l10n;
    final profile = context.read<HealthProfileBloc>().state.profile;
    final items = state.recentScans.take(maxItems).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: l10n.recentScans,
          actionLabel: l10n.viewAll,
          onAction: () => context.go('/history'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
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
            largeColumns: 2,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.md,
            children: [
              for (final entry in items)
                if (MockProducts.findById(entry.productId) case final prod?)
                  JCProductCard(
                    product: prod,
                    level: entry.generalLevel,
                    hasPersonalizedAlert: entry.hasPersonalizedAlert,
                    isSaved: savedIds.contains(prod.id),
                    heroTagPrefix: 'home_recent',
                    subtitleNote: JCDomainL10n.localizedRelativeDate(
                      context,
                      entry.scannedAt,
                    ),
                    onSpeak: () => JCVoiceQuickHelper.speakProduct(
                      context,
                      product: prod,
                      profile: profile,
                    ),
                    onToggleSave: () => context.read<ProductBloc>().add(
                      ProductSaveToggled(prod.id),
                    ),
                    onTap: () => context.push('/analysis/result/${prod.id}'),
                  ),
            ],
          ),
      ],
    );
  }

  Widget _buildPopularIngredientsSection(
    BuildContext context, {
    required JCColorTokens colors,
    required TextTheme textTheme,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final featured = MockIngredients.byId.values.take(6).toList();
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    final cardHeight = 148 + ((scale - 1.0).clamp(0.0, 0.8) * 44);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: context.l10n.popularIngredients,
          actionLabel: context.l10n.viewAll,
          onAction: () => context.push('/ingredients'),
        ),
        const SizedBox(height: AppSpacing.sm + 2),
        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: featured.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AppSpacing.sm + 2),
            itemBuilder: (context, index) {
              final ing = featured[index];
              final (accent, tintBg, icon) = switch (ing.concernLevel) {
                IngredientConcernLevel.elevated => (
                  colors.highConcern,
                  colors.highConcernContainer,
                  LucideIcons.triangleAlert,
                ),
                IngredientConcernLevel.moderate => (
                  colors.caution,
                  colors.cautionContainer,
                  LucideIcons.flaskConical,
                ),
                IngredientConcernLevel.low => (
                  colors.safe,
                  colors.safeContainer,
                  LucideIcons.leaf,
                ),
              };
              return SizedBox(
                width: 164,
                child: AppCard(
                  onTap: () => context.push('/ingredients/${ing.id}'),
                  gradient: JCGradients.statusWash(
                    accent,
                    tintBg,
                    colors,
                    isDark,
                  ),
                  borderColor: accent.withValues(alpha: isDark ? 0.35 : 0.24),
                  borderRadius: 22,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          gradient: JCGradients.iconSphere(
                            accent,
                            Color.lerp(accent, Colors.black, 0.14)!,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: isDark
                              ? null
                              : [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.26),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                        ),
                        child: Icon(icon, size: 22, color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        JCDomainL10n.ingredientName(context, ing),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tintBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          JCDomainL10n.ingredientPurpose(context, ing),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSavedPreviewSection(
    BuildContext context, {
    required ProductState productState,
    required HealthProfile profile,
  }) {
    final saved = productState.savedProducts.take(2).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: context.l10n.savedProducts,
          actionLabel: context.l10n.viewAll,
          onAction: () => context.go('/saved'),
        ),
        const SizedBox(height: AppSpacing.md),
        ResponsiveWrapGrid(
          compactColumns: 1,
          mediumColumns: 2,
          expandedColumns: 2,
          largeColumns: 2,
          children: [
            for (final product in saved)
              Builder(
                builder: (context) {
                  final analysis = _riskEngine.analyze(
                    product: product,
                    resolvedIngredients: MockIngredients.resolve(
                      product.ingredientIds,
                    ),
                    profile: profile,
                  );
                  return JCProductCard(
                    product: product,
                    level: analysis.overallDisplayLevel,
                    hasPersonalizedAlert: analysis.personalized.hasAlerts,
                    isSaved: true,
                    heroTagPrefix: 'home_saved',
                    onSpeak: () => JCVoiceQuickHelper.speakProduct(
                      context,
                      product: product,
                      profile: profile,
                      analysis: analysis,
                    ),
                    onToggleSave: () => context.read<ProductBloc>().add(
                      ProductSaveToggled(product.id),
                    ),
                    onTap: () => context.push('/analysis/result/${product.id}'),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildAlertsSection(BuildContext context, {required HomeState state}) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: l10n.healthSafetyTipsTitle,
          actionLabel: l10n.viewAll,
          onAction: () => context.push('/notifications'),
        ),
        const SizedBox(height: AppSpacing.md),
        for (int i = 0; i < state.safetyAlerts.length; i++) ...[
          JCAlertCard(
            alert: state.safetyAlerts[i],
            onTap: () => context.push('/notifications'),
          ),
          if (i < state.safetyAlerts.length - 1)
            const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildSearchResults(
    BuildContext context, {
    required List<Product> results,
    required HealthProfile profile,
    required Set<String> savedIds,
  }) {
    final l10n = context.l10n;
    if (results.isEmpty) {
      return JCEmptyState(
        title: l10n.noMatchingProductsTitle,
        description: l10n.noMatchingProductsSub,
        actionLabel: l10n.browseCatalogLabel,
        onAction: () => context.push('/explore'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        JCSectionHeader(
          title: '${l10n.matchesLabel} (${results.length})',
          actionLabel: l10n.exploreAllLabel,
          onAction: () => context.push('/explore'),
        ),
        const SizedBox(height: AppSpacing.md),
        ResponsiveWrapGrid(
          compactColumns: 1,
          mediumColumns: 2,
          expandedColumns: 2,
          largeColumns: 3,
          children: [
            for (final product in results)
              Builder(
                builder: (context) {
                  final analysis = _riskEngine.analyze(
                    product: product,
                    resolvedIngredients: MockIngredients.resolve(
                      product.ingredientIds,
                    ),
                    profile: profile,
                  );
                  return JCProductCard(
                    product: product,
                    level: analysis.overallDisplayLevel,
                    hasPersonalizedAlert: analysis.personalized.hasAlerts,
                    isSaved: savedIds.contains(product.id),
                    heroTagPrefix: 'home_search',
                    onSpeak: () => JCVoiceQuickHelper.speakProduct(
                      context,
                      product: product,
                      profile: profile,
                      analysis: analysis,
                    ),
                    onToggleSave: () => context.read<ProductBloc>().add(
                      ProductSaveToggled(product.id),
                    ),
                    onTap: () => context.push('/analysis/result/${product.id}'),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _QuickIconTile extends StatelessWidget {
  const _QuickIconTile({
    required this.title,
    required this.icon,
    required this.tint,
    required this.tintEnd,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color tint;
  final Color tintEnd;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      gradient: JCGradients.categoryTile(tint, colors, isDark),
      borderRadius: 22,
      padding: const EdgeInsets.all(AppSpacing.base),
      borderColor: tint.withValues(alpha: isDark ? 0.35 : 0.24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: JCGradients.iconSphere(tint, tintEnd),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: tint.withValues(alpha: 0.30),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                ),
                child: Icon(icon, size: 22, color: Colors.white),
              ),
              const Spacer(),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: isDark ? 0.24 : 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.arrowUpRight,
                  size: 16,
                  color: tint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

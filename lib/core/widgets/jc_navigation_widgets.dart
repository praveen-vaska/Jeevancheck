import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/localization/jc_domain_l10n.dart';
import '../../app/localization/l10n_ext.dart';
import '../animations/animation_config.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'jc_illustrations.dart';

class JCNavDestination {
  const JCNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
    this.isPrimaryScan = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String route;
  final bool isPrimaryScan;
}

/// Primary 5-section navigation matching Master Prompt Section 5:
/// 1. Home, 2. History, 3. Scan (central prominent action), 4. Saved, 5. Profile.
const List<JCNavDestination> jcPrimaryDestinations = [
  JCNavDestination(
    label: 'Home',
    icon: LucideIcons.house,
    selectedIcon: LucideIcons.house,
    route: '/home',
  ),
  JCNavDestination(
    label: 'History',
    icon: LucideIcons.history,
    selectedIcon: LucideIcons.history,
    route: '/history',
  ),
  JCNavDestination(
    label: 'Scan',
    icon: LucideIcons.scanLine,
    selectedIcon: LucideIcons.scanLine,
    route: '/scanner',
    isPrimaryScan: true,
  ),
  JCNavDestination(
    label: 'Saved',
    icon: LucideIcons.bookmark,
    selectedIcon: LucideIcons.bookmark,
    route: '/saved',
  ),
  JCNavDestination(
    label: 'Profile',
    icon: LucideIcons.userRound,
    selectedIcon: LucideIcons.userRound,
    route: '/profile',
  ),
];

String _localizedNavLabel(BuildContext context, String route, String fallback) {
  final l10n = context.l10n;
  return switch (route) {
    '/home' => l10n.navHome,
    '/history' => l10n.navHistory,
    '/scanner' => l10n.navScan,
    '/saved' => l10n.navSaved,
    '/profile' => l10n.navProfile,
    _ => fallback,
  };
}

class JCBottomNavigation extends StatefulWidget {
  const JCBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  State<JCBottomNavigation> createState() => _JCBottomNavigationState();
}

class _JCBottomNavigationState extends State<JCBottomNavigation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  late double _fromIndex;
  late double _toIndex;

  @override
  void initState() {
    super.initState();
    final initial =
        widget.selectedIndex.clamp(0, jcPrimaryDestinations.length - 1).toDouble();
    _fromIndex = initial;
    _toIndex = initial;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(JCBottomNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next =
        widget.selectedIndex.clamp(0, jcPrimaryDestinations.length - 1).toDouble();
    if (next != _toIndex) {
      final live = _fromIndex + (_toIndex - _fromIndex) * _curved.value;
      _fromIndex = live;
      _toIndex = next;
      if (AnimationConfig.reduceMotion(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    const topOverhang = 24.0;
    const barBodyHeight = 62.0;
    final totalHeight = topOverhang + barBodyHeight + bottomInset;

    final haloColor = isDark ? colors.elevatedSurface : Colors.white;
    const activeIconColor = Color(0xFFFFDE7D);

    return SizedBox(
      height: totalHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final count = jcPrimaryDestinations.length;
          final slotWidth = width / count;
          final orbDiameter = math.min(50.0, slotWidth * 0.72);

          return AnimatedBuilder(
            animation: _curved,
            builder: (context, _) {
              final t = _curved.value;
              final animPos = _fromIndex + (_toIndex - _fromIndex) * t;
              final centerX = (animPos + 0.5) * slotWidth;
              final liftDip =
                  _controller.isAnimating ? math.sin(t * math.pi) * 6.5 : 0.0;
              final orbScale =
                  _controller.isAnimating ? 1.0 + math.sin(t * math.pi) * 0.08 : 1.0;
              final orbLeft = (centerX - orbDiameter / 2).clamp(
                4.0,
                math.max(4.0, width - orbDiameter - 4.0),
              );

              final fromIdx = _fromIndex.round().clamp(0, count - 1);
              final toIdx = _toIndex.round().clamp(0, count - 1);
              final navPal = JCGradients.navBarColors(colors, isDark);
              final barBgTop = navPal.$1;
              final barBgBottom = navPal.$2;

              final iconSlotIdx =
                  (_controller.isAnimating && t < 0.42) ? fromIdx : toIdx;
              final activeDest = jcPrimaryDestinations[iconSlotIdx];

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _CurvedNotchBarPainter(
                        centerX: centerX,
                        slotWidth: slotWidth,
                        orbDiameter: orbDiameter,
                        topOverhang: topOverhang,
                        barTopColor: barBgTop,
                        barBottomColor: barBgBottom,
                        edgeSheenColor: Colors.white.withValues(
                          alpha: isDark ? 0.12 : 0.22,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: orbLeft.toDouble(),
                    top: 3.0 + liftDip,
                    child: IgnorePointer(
                      child: Transform.scale(
                        scale: orbScale,
                        child: Container(
                          width: orbDiameter,
                          height: orbDiameter,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                Color.lerp(barBgTop, Colors.white, 0.12)!,
                                barBgTop,
                                barBgBottom,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: haloColor, width: 3.0),
                            boxShadow: [
                              BoxShadow(
                                color: barBgTop.withValues(alpha: 0.40),
                                blurRadius: 14,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: AnimatedSwitcher(
                            duration: AnimationConfig.effectiveDuration(
                              context,
                              AnimationConfig.fast,
                            ),
                            transitionBuilder: (child, anim) => ScaleTransition(
                              scale: anim,
                              child: FadeTransition(opacity: anim, child: child),
                            ),
                            child: Icon(
                              activeDest.selectedIcon,
                              key: ValueKey(activeDest.route),
                              size: orbDiameter * 0.44,
                              color: activeIconColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: topOverhang,
                        bottom: bottomInset,
                      ),
                      child: Row(
                        children: [
                          for (int i = 0; i < count; i++)
                            _buildTabItem(
                              context,
                              index: i,
                              destination: jcPrimaryDestinations[i],
                              textTheme: textTheme,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildTabItem(
    BuildContext context, {
    required int index,
    required JCNavDestination destination,
    required TextTheme textTheme,
  }) {
    final isSelected = widget.selectedIndex == index;
    final label = _localizedNavLabel(
      context,
      destination.route,
      destination.label,
    );

    return Expanded(
      child: Semantics(
        button: true,
        selected: isSelected,
        label: destination.isPrimaryScan ? context.l10n.scanAProduct : label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => widget.onSelect(index),
          child: Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 7),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AnimatedOpacity(
                  opacity: isSelected ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    destination.icon,
                    size: 20,
                    color: Colors.white.withValues(alpha: 0.74),
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.74),
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CurvedNotchBarPainter extends CustomPainter {
  const _CurvedNotchBarPainter({
    required this.centerX,
    required this.slotWidth,
    required this.orbDiameter,
    required this.topOverhang,
    required this.barTopColor,
    required this.barBottomColor,
    required this.edgeSheenColor,
  });

  final double centerX;
  final double slotWidth;
  final double orbDiameter;
  final double topOverhang;
  final Color barTopColor;
  final Color barBottomColor;
  final Color edgeSheenColor;

  @override
  void paint(Canvas canvas, Size size) {
    final halfValley = math.max(orbDiameter * 0.92, slotWidth * 0.62);
    final depth = orbDiameter * 0.60;
    final leftX = centerX - halfValley;
    final rightX = centerX + halfValley;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final curvePath = Path()
      ..moveTo(math.min(0.0, leftX) - 4, topOverhang)
      ..lineTo(leftX, topOverhang)
      ..cubicTo(
        leftX + halfValley * 0.44,
        topOverhang,
        centerX - halfValley * 0.40,
        topOverhang + depth,
        centerX,
        topOverhang + depth,
      )
      ..cubicTo(
        centerX + halfValley * 0.40,
        topOverhang + depth,
        rightX - halfValley * 0.44,
        topOverhang,
        rightX,
        topOverhang,
      )
      ..lineTo(math.max(size.width, rightX) + 4, topOverhang);

    final fillPath = Path.from(curvePath)
      ..lineTo(math.max(size.width, rightX) + 4, size.height + 2)
      ..lineTo(math.min(0.0, leftX) - 4, size.height + 2)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [barTopColor, barBottomColor],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(0, topOverhang, size.width, size.height - topOverhang),
      );

    canvas.drawPath(fillPath, fillPaint);

    // Subtle specular highlight tracing the curved top edge (zero grey artifacts).
    canvas.drawPath(
      curvePath,
      Paint()
        ..color = edgeSheenColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_CurvedNotchBarPainter oldDelegate) =>
      oldDelegate.centerX != centerX ||
      oldDelegate.slotWidth != slotWidth ||
      oldDelegate.barTopColor != barTopColor ||
      oldDelegate.barBottomColor != barBottomColor;
}

class JCNavigationRail extends StatelessWidget {
  const JCNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.onOpenAlerts,
    required this.onOpenNyayaGuide,
    this.unreadAlertCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onOpenAlerts;
  final VoidCallback onOpenNyayaGuide;
  final int unreadAlertCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.divider)),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isShort = constraints.maxHeight < 540;
            final trailingActions = Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.base,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Complaints & Rights',
                    icon: const Icon(LucideIcons.scale, size: 20),
                    onPressed: onOpenNyayaGuide,
                  ),
                  IconButton(
                    tooltip: 'Safety Alerts',
                    icon: Badge(
                      isLabelVisible: unreadAlertCount > 0,
                      label: Text('$unreadAlertCount'),
                      child: const Icon(LucideIcons.bell, size: 20),
                    ),
                    onPressed: onOpenAlerts,
                  ),
                ],
              ),
            );

            final rail = NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              labelType: NavigationRailLabelType.all,
              backgroundColor: colors.surface,
              leading: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.md,
                  bottom: AppSpacing.base,
                ),
                child: Column(
                  children: [
                    const JCIllustration(
                      type: JCIllustrationType.brandLogo,
                      size: 40,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Tooltip(
                      message: 'Quick Scan',
                      child: FloatingActionButton.small(
                        heroTag: 'rail_scan_fab',
                        backgroundColor: colors.brand,
                        foregroundColor: Colors.white,
                        onPressed: () => onSelect(2),
                        child: const Icon(LucideIcons.scanLine, size: 18),
                      ),
                    ),
                  ],
                ),
              ),
              trailing: isShort
                  ? trailingActions
                  : Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: trailingActions,
                      ),
                    ),
              destinations: [
                for (final dest in jcPrimaryDestinations)
                  NavigationRailDestination(
                    icon: Icon(dest.icon),
                    selectedIcon: Icon(dest.selectedIcon),
                    label: Text(
                      _localizedNavLabel(context, dest.route, dest.label),
                    ),
                  ),
              ],
            );

            if (!isShort) return rail;

            return SingleChildScrollView(
              child: IntrinsicHeight(child: rail),
            );
          },
        ),
      ),
    );
  }
}

class JCSidebar extends StatelessWidget {
  const JCSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.onNavigateRoute,
    required this.userName,
    this.unreadAlertCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final ValueChanged<String> onNavigateRoute;
  final String userName;
  final int unreadAlertCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 264,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.divider)),
      ),
      child: SafeArea(
        right: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  const JCIllustration(
                    type: JCIllustrationType.brandLogo,
                    size: 40,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          AppConstants.tagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => onSelect(2),
                  icon: const Icon(LucideIcons.scanLine, size: 18),
                  label: Text(context.l10n.scanAProduct),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      context.l10n.workspaceSectionHeader,
                      style: textTheme.labelSmall,
                    ),
                  ),
                  for (int i = 0; i < jcPrimaryDestinations.length; i++)
                    _SidebarTile(
                      label: _localizedNavLabel(
                        context,
                        jcPrimaryDestinations[i].route,
                        jcPrimaryDestinations[i].label,
                      ),
                      icon: jcPrimaryDestinations[i].icon,
                      selected: selectedIndex == i,
                      onTap: () => onSelect(i),
                    ),
                  const SizedBox(height: AppSpacing.base),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      context.l10n.toolsExplorerSectionHeader,
                      style: textTheme.labelSmall,
                    ),
                  ),
                  _SidebarTile(
                    label: context.l10n.ingredientExplorer,
                    icon: LucideIcons.flaskConical,
                    onTap: () => onNavigateRoute('/ingredients'),
                  ),
                  _SidebarTile(
                    label: context.l10n.exploreTitle,
                    icon: LucideIcons.compass,
                    onTap: () => onNavigateRoute('/explore'),
                  ),
                  _SidebarTile(
                    label: context.l10n.consumerComplaints,
                    icon: LucideIcons.fileWarning,
                    onTap: () => onNavigateRoute('/complaints'),
                  ),
                  _SidebarTile(
                    label: context.l10n.voiceAssistantLabel,
                    icon: LucideIcons.mic,
                    onTap: () => onNavigateRoute('/voice-assistant'),
                  ),
                  _SidebarTile(
                    label: JCDomainL10n.langCode(context) == 'te'
                        ? 'గడువు తనిఖీ'
                        : JCDomainL10n.langCode(context) == 'hi'
                            ? 'समाप्ति तिथि जांच'
                            : 'Expiry Checker',
                    icon: LucideIcons.calendarClock,
                    onTap: () => onNavigateRoute('/expiry-checker'),
                  ),
                  _SidebarTile(
                    label: context.l10n.compareProductsTitle,
                    icon: LucideIcons.gitCompareArrows,
                    onTap: () => onNavigateRoute('/product/compare'),
                  ),
                  _SidebarTile(
                    label: context.l10n.healthProfileTitle,
                    icon: LucideIcons.heartPulse,
                    onTap: () => onNavigateRoute('/profile/health'),
                  ),
                  _SidebarTile(
                    label: context.l10n.notificationsTitle,
                    icon: LucideIcons.bell,
                    badgeCount: unreadAlertCount,
                    onTap: () => onNavigateRoute('/notifications'),
                  ),
                ],
              ),
            ),
            Divider(color: colors.divider),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: InkWell(
                borderRadius: AppRadius.mdAll,
                onTap: () => onNavigateRoute('/settings'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 17,
                        backgroundColor: colors.brandSoft,
                        child: Text(
                          userName.isNotEmpty ? userName[0].toUpperCase() : 'J',
                          style: TextStyle(
                            color: colors.brand,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelLarge,
                            ),
                            Text(
                              context.l10n.settingsThemeSub,
                              style: textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        LucideIcons.settings,
                        size: 18,
                        color: colors.secondaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.jcColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected ? colors.brandSoft : Colors.transparent,
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 3,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? colors.brand : colors.secondaryText,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? colors.brand : colors.primaryText,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.critical,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

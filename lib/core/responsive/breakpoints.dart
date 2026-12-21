import 'package:material_ui/material_ui.dart';

enum WindowSizeClass {
  compact, // 0 - 599
  medium, // 600 - 899
  expanded, // 900 - 1199
  largeDesktop, // 1200 - 1599
  extraLarge, // 1600+
}

abstract final class Breakpoints {
  static const double compactMax = 599;
  static const double mediumMax = 899;
  static const double expandedMax = 1199;
  static const double largeDesktopMax = 1599;

  static const double contentMaxWidth = 1240;
  static const double formMaxWidth = 560;
  static const double readingMaxWidth = 840;

  static WindowSizeClass fromWidth(double width) {
    if (width <= compactMax) return WindowSizeClass.compact;
    if (width <= mediumMax) return WindowSizeClass.medium;
    if (width <= expandedMax) return WindowSizeClass.expanded;
    if (width <= largeDesktopMax) return WindowSizeClass.largeDesktop;
    return WindowSizeClass.extraLarge;
  }
}

extension ResponsiveContext on BuildContext {
  Size get windowSize => MediaQuery.sizeOf(this);

  WindowSizeClass get sizeClass => Breakpoints.fromWidth(windowSize.width);

  bool get isCompact => sizeClass == WindowSizeClass.compact;
  bool get isMedium => sizeClass == WindowSizeClass.medium;
  bool get isExpanded => sizeClass == WindowSizeClass.expanded;
  bool get isLargeDesktop => sizeClass == WindowSizeClass.largeDesktop;
  bool get isExtraLarge => sizeClass == WindowSizeClass.extraLarge;

  bool get usesBottomNav => isCompact;
  bool get usesNavRail => isMedium || isExpanded;
  bool get usesSidebar => isLargeDesktop || isExtraLarge;

  EdgeInsets get adaptivePagePadding {
    return switch (sizeClass) {
      WindowSizeClass.compact => const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      WindowSizeClass.medium => const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 20,
        ),
      WindowSizeClass.expanded => const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 24,
        ),
      WindowSizeClass.largeDesktop || WindowSizeClass.extraLarge =>
        const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
    };
  }
}

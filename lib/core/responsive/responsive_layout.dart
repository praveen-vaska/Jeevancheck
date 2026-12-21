import 'package:material_ui/material_ui.dart';

import 'breakpoints.dart';

typedef ResponsiveWidgetBuilder = Widget Function(
  BuildContext context,
  WindowSizeClass sizeClass,
  BoxConstraints constraints,
);

/// Builds adaptive layouts strictly from available box constraints rather than
/// device assumptions or top-level orientation checks.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.builder,
  });

  final ResponsiveWidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final sizeClass = Breakpoints.fromWidth(effectiveWidth);
        return builder(context, sizeClass, constraints);
      },
    );
  }
}

/// Constrains page content on wide desktop screens so lines stay legible and
/// cards never stretch awkwardly across ultra-wide viewports.
class ResponsiveConstrainedContainer extends StatelessWidget {
  const ResponsiveConstrainedContainer({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.contentMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? context.adaptivePagePadding,
          child: child,
        ),
      ),
    );
  }
}

/// Intrinsic-height safe multi-column responsive grid built using Row/Column
/// rows so cards automatically adapt to text scaling without RenderFlex overflow.
class ResponsiveWrapGrid extends StatelessWidget {
  const ResponsiveWrapGrid({
    super.key,
    required this.children,
    this.spacing = 16,
    this.runSpacing = 16,
    this.compactColumns = 1,
    this.mediumColumns = 2,
    this.expandedColumns = 3,
    this.largeColumns = 4,
  });

  final List<Widget> children;
  final double spacing;
  final double runSpacing;
  final int compactColumns;
  final int mediumColumns;
  final int expandedColumns;
  final int largeColumns;

  int _columnsForWidth(double width) {
    final sizeClass = Breakpoints.fromWidth(width);
    return switch (sizeClass) {
      WindowSizeClass.compact => compactColumns,
      WindowSizeClass.medium => mediumColumns,
      WindowSizeClass.expanded => expandedColumns,
      WindowSizeClass.largeDesktop || WindowSizeClass.extraLarge =>
        largeColumns,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final columns = _columnsForWidth(width).clamp(1, 6);

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) SizedBox(height: runSpacing),
              ],
            ],
          );
        }

        final itemWidth = (width - (spacing * (columns - 1))) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: runSpacing,
          children: [
            for (final child in children)
              SizedBox(
                width: itemWidth > 0 ? itemWidth : width,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

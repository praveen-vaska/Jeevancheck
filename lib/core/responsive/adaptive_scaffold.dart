import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/notifications/presentation/bloc/notification_bloc.dart';
import '../animations/animation_config.dart';
import '../widgets/jc_navigation_widgets.dart';
import 'breakpoints.dart';

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  void _onSelectTab(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = context.select<NotificationBloc, int>(
      (bloc) => bloc.state.unreadCount,
    );
    final userName = context.select<AuthBloc, String>(
      (bloc) => bloc.state.user?.name ?? 'Guest Explorer',
    );
    final smoothBody = _SmoothTabBody(
      tabIndex: navigationShell.currentIndex,
      child: navigationShell,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = Breakpoints.fromWidth(constraints.maxWidth);

        if (sizeClass == WindowSizeClass.compact) {
          return Scaffold(
            extendBody: true,
            body: smoothBody,
            bottomNavigationBar: JCBottomNavigation(
              selectedIndex: navigationShell.currentIndex,
              onSelect: _onSelectTab,
            ),
          );
        }

        if (sizeClass == WindowSizeClass.medium ||
            sizeClass == WindowSizeClass.expanded) {
          return Scaffold(
            body: Row(
              children: [
                JCNavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onSelect: _onSelectTab,
                  unreadAlertCount: unreadCount,
                  onOpenAlerts: () => context.push('/notifications'),
                  onOpenNyayaGuide: () => context.push('/nyayaguide'),
                ),
                Expanded(child: smoothBody),
              ],
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              JCSidebar(
                selectedIndex: navigationShell.currentIndex,
                onSelect: _onSelectTab,
                onNavigateRoute: (route) => context.push(route),
                userName: userName,
                unreadAlertCount: unreadCount,
              ),
              Expanded(child: smoothBody),
            ],
          ),
        );
      },
    );
  }
}

/// Smoothly fades and nudges tab body content in sync with bottom navbar
/// transitions without recreating StatefulNavigationShell branches.
class _SmoothTabBody extends StatefulWidget {
  const _SmoothTabBody({
    required this.tabIndex,
    required this.child,
  });

  final int tabIndex;
  final Widget child;

  @override
  State<_SmoothTabBody> createState() => _SmoothTabBodyState();
}

class _SmoothTabBodyState extends State<_SmoothTabBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curved;
  int _direction = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      value: 1.0,
    );
    _curved = CurvedAnimation(
      parent: _controller,
      curve: AnimationConfig.standardCurve,
    );
  }

  @override
  void didUpdateWidget(_SmoothTabBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tabIndex != widget.tabIndex) {
      _direction = widget.tabIndex >= oldWidget.tabIndex ? 1 : -1;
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
    if (AnimationConfig.reduceMotion(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _curved,
      builder: (context, child) {
        final progress = _curved.value;
        final dx = (1.0 - progress) * 14.0 * _direction;
        return Opacity(
          opacity: 0.72 + (0.28 * progress),
          child: Transform.translate(offset: Offset(dx, 0), child: child),
        );
      },
      child: widget.child,
    );
  }
}

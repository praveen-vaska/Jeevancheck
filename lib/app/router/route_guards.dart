import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'route_names.dart';

/// Declarative GoRouter authentication & onboarding guard with redirect restoration.
class AppRouteGuard {
  const AppRouteGuard({
    required this.authBloc,
    required this.onboardingCubit,
    this.enabled = true,
  });

  final AuthBloc authBloc;
  final OnboardingCubit onboardingCubit;
  final bool enabled;

  static const Set<String> _publicPaths = {
    RoutePaths.splash,
    RoutePaths.onboarding,
    RoutePaths.login,
    RoutePaths.register,
    RoutePaths.forgotPassword,
    RoutePaths.welcome,
    '/auth/login',
    '/auth/register',
    '/auth/forgot-password',
    '/auth/otp',
  };

  String? redirect(GoRouterState state) {
    if (!enabled) return null;

    final location = state.uri.path;
    final isPublic = _publicPaths.contains(location);
    final isAuthenticated = authBloc.state.isAuthenticated;

    // Wait on splash while session & onboarding load.
    if (location == RoutePaths.splash) return null;

    // If onboarding isn't completed yet and an unauthenticated user hits a
    // protected route, send them through onboarding first.
    if (!isAuthenticated &&
        onboardingCubit.state.isLoaded &&
        !onboardingCubit.state.isCompleted &&
        location != RoutePaths.onboarding &&
        !isPublic) {
      return RoutePaths.onboarding;
    }

    // Prevent unauthenticated access to protected routes and preserve target.
    if (!isAuthenticated && !isPublic) {
      final target = Uri.encodeComponent(state.uri.toString());
      return '${RoutePaths.login}?redirect=$target';
    }

    // Redirect signed-in users away from auth screens (unless onboarding/setup).
    if (isAuthenticated &&
        (location == RoutePaths.login ||
            location == RoutePaths.register ||
            location == RoutePaths.welcome ||
            location == '/auth/login' ||
            location == '/auth/register')) {
      final redirectTo = state.uri.queryParameters['redirect'];
      if (redirectTo != null &&
          redirectTo.isNotEmpty &&
          redirectTo.startsWith('/')) {
        return redirectTo;
      }
      return RoutePaths.home;
    }

    return null;
  }
}

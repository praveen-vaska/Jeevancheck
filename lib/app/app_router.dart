import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/animations/animation_config.dart';
import '../core/responsive/adaptive_scaffold.dart';
import '../features/analysis/presentation/pages/analysis_loading_page.dart';
import '../features/analysis/presentation/pages/product_analysis_page.dart';
import '../features/authentication/presentation/pages/forgot_password_page.dart';
import '../features/authentication/presentation/pages/login_page.dart';
import '../features/authentication/presentation/pages/register_page.dart';
import '../features/authentication/presentation/pages/welcome_page.dart';
import '../features/expiry_checker/presentation/pages/expiry_checker_page.dart';
import '../features/health_profile/presentation/pages/health_profile_page.dart';
import '../features/history/presentation/pages/history_page.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/ingredients/presentation/pages/ingredient_detail_page.dart';
import '../features/ingredients/presentation/pages/ingredients_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/nyayaguide/presentation/pages/nyayaguide_chat_page.dart';
import '../features/nyayaguide/presentation/pages/nyayaguide_complaint_page.dart';
import '../features/nyayaguide/presentation/pages/nyayaguide_page.dart';
import '../features/ocr/domain/ocr_models.dart';
import '../features/ocr/presentation/pages/ocr_review_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/onboarding/presentation/pages/splash_page.dart';
import '../features/product_comparison/presentation/pages/product_comparison_page.dart';
import '../features/products/presentation/pages/explore_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/saved_products/presentation/pages/saved_products_page.dart';
import '../features/scanner/domain/scanner_repository.dart';
import '../features/scanner/presentation/pages/scanner_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/voice_assistant/presentation/pages/voice_assistant_page.dart';
import '../shared/models/product_models.dart';
import '../shared/models/user_and_alert_models.dart';
import 'router/route_guards.dart';
import 'router/route_names.dart';

CustomTransitionPage<void> _buildTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 200),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (AnimationConfig.reduceMotion(context)) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: AnimationConfig.standardCurve,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.025, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

ProductCategory? _parseCategoryParam(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  for (final cat in ProductCategory.values) {
    if (cat.name.toLowerCase() == raw.toLowerCase() ||
        cat.label.toLowerCase() == raw.toLowerCase()) {
      return cat;
    }
  }
  return null;
}

GoRouter createAppRouter({
  String initialLocation = RoutePaths.splash,
  Duration splashDelay = AnimationConfig.splash,
  AppRouteGuard? routeGuard,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    redirect: routeGuard != null ? (_, state) => routeGuard.redirect(state) : null,
    routes: [
      GoRoute(
        name: RouteNames.splash,
        path: RoutePaths.splash,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: SplashPage(autoNavigateDelay: splashDelay),
        ),
      ),
      GoRoute(
        name: RouteNames.onboarding,
        path: RoutePaths.onboarding,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const OnboardingPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.login,
        path: RoutePaths.login,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: LoginPage(redirectTo: state.uri.queryParameters['redirect']),
        ),
      ),
      GoRoute(
        name: RouteNames.register,
        path: RoutePaths.register,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const RegisterPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.forgotPassword,
        path: RoutePaths.forgotPassword,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const ForgotPasswordPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.welcome,
        path: RoutePaths.welcome,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const WelcomePage(),
        ),
      ),
      GoRoute(
        path: '/auth/login',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: LoginPage(redirectTo: state.uri.queryParameters['redirect']),
        ),
      ),
      GoRoute(
        path: '/auth/register',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const RegisterPage(),
        ),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const ForgotPasswordPage(),
        ),
      ),
      GoRoute(
        path: '/auth/otp',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const OtpVerificationPage(),
        ),
      ),

      // Main 5-tab Adaptive Shell: Home, History, Scan, Saved, Profile
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AdaptiveScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.home,
                path: RoutePaths.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.history,
                path: RoutePaths.history,
                builder: (context, state) => const HistoryPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.scanner,
                path: RoutePaths.scanner,
                builder: (context, state) => ScannerPage(
                  initialCategory: _parseCategoryParam(
                    state.uri.queryParameters['category'],
                  ),
                ),
                routes: [
                  GoRoute(
                    name: RouteNames.scannerBarcode,
                    path: 'barcode',
                    builder: (context, state) => ScannerPage(
                      initialMode: ScanInputMode.barcode,
                      initialCategory: _parseCategoryParam(
                        state.uri.queryParameters['category'],
                      ),
                    ),
                  ),
                  GoRoute(
                    name: RouteNames.scannerCamera,
                    path: 'camera',
                    builder: (context, state) => ScannerPage(
                      initialMode: ScanInputMode.labelOcr,
                      initialCategory: _parseCategoryParam(
                        state.uri.queryParameters['category'],
                      ),
                    ),
                  ),
                  GoRoute(
                    name: RouteNames.scannerGallery,
                    path: 'gallery',
                    builder: (context, state) => ScannerPage(
                      initialMode: ScanInputMode.uploadImage,
                      initialCategory: _parseCategoryParam(
                        state.uri.queryParameters['category'],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.saved,
                path: RoutePaths.saved,
                builder: (context, state) => const SavedProductsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                name: RouteNames.profile,
                path: RoutePaths.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        name: RouteNames.ocrReview,
        path: RoutePaths.ocrReview,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: OcrReviewPage(
            initialDraft: state.extra is OcrParsedLabel
                ? state.extra as OcrParsedLabel
                : null,
          ),
        ),
      ),
      GoRoute(
        name: RouteNames.analysisLoading,
        path: RoutePaths.analysisLoading,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: AnalysisLoadingPage(
            payload: state.extra is Map<String, dynamic>
                ? state.extra as Map<String, dynamic>
                : null,
          ),
        ),
      ),
      GoRoute(
        name: RouteNames.analysisResult,
        path: '/analysis/result/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? 'prod_choc_01';
          final extra = state.extra;
          return _buildTransitionPage(
            state: state,
            child: ProductAnalysisPage(
              productId: id,
              customProduct: extra is Product ? extra : null,
            ),
          );
        },
      ),
      GoRoute(
        name: RouteNames.historyDetail,
        path: '/history/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? 'prod_choc_01';
          return _buildTransitionPage(
            state: state,
            child: ProductAnalysisPage(productId: id),
          );
        },
      ),

      GoRoute(
        name: RouteNames.explore,
        path: RoutePaths.explore,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const ExplorePage(),
        ),
      ),

      // Product Comparison MUST precede /product/:id
      GoRoute(
        name: RouteNames.productCompare,
        path: '/product/compare',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: ProductComparisonPage(
            initialProductId: state.uri.queryParameters['id'],
          ),
        ),
      ),
      GoRoute(
        name: RouteNames.productDetail,
        path: '/product/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? 'prod_choc_01';
          final extra = state.extra;
          return _buildTransitionPage(
            state: state,
            child: ProductAnalysisPage(
              productId: id,
              customProduct: extra is Product ? extra : null,
            ),
          );
        },
      ),

      GoRoute(
        name: RouteNames.ingredients,
        path: RoutePaths.ingredients,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const IngredientsPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.ingredientDetail,
        path: '/ingredients/:id',
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: IngredientDetailPage(
            ingredientId: state.pathParameters['id'] ?? 'cane_sugar',
          ),
        ),
      ),

      GoRoute(
        name: RouteNames.expiryChecker,
        path: RoutePaths.expiryChecker,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const ExpiryCheckerPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.healthProfile,
        path: RoutePaths.healthProfile,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: HealthProfilePage(
            isGuidedSetup: state.uri.queryParameters['setup'] == 'true',
          ),
        ),
      ),
      GoRoute(
        name: RouteNames.healthProfileEdit,
        path: RoutePaths.profileHealth,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const HealthProfilePage(isGuidedSetup: false),
        ),
      ),
      GoRoute(
        name: RouteNames.complaints,
        path: RoutePaths.complaints,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: NyayaGuideComplaintPage(
            initialDraft: state.extra is ComplaintDraft
                ? state.extra as ComplaintDraft
                : null,
          ),
        ),
      ),
      GoRoute(
        name: RouteNames.nyayaGuide,
        path: RoutePaths.nyayaGuide,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const NyayaGuidePage(),
        ),
        routes: [
          GoRoute(
            name: RouteNames.nyayaGuideChat,
            path: 'chat',
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: const NyayaGuideChatPage(),
            ),
          ),
          GoRoute(
            path: 'complaint',
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: NyayaGuideComplaintPage(
                initialDraft: state.extra is ComplaintDraft
                    ? state.extra as ComplaintDraft
                    : null,
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        name: RouteNames.voiceAssistant,
        path: RoutePaths.voiceAssistant,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const VoiceAssistantPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.notifications,
        path: RoutePaths.notifications,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const NotificationsPage(),
        ),
      ),
      GoRoute(
        name: RouteNames.settings,
        path: RoutePaths.settings,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const SettingsPage(),
        ),
        routes: [
          GoRoute(
            name: RouteNames.settingsPrivacy,
            path: 'privacy',
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: const PrivacySettingsPage(),
            ),
          ),
          GoRoute(
            name: RouteNames.settingsAccessibility,
            path: 'accessibility',
            pageBuilder: (context, state) => _buildTransitionPage(
              state: state,
              child: const AccessibilitySettingsPage(),
            ),
          ),
        ],
      ),
    ],
  );
}

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeevancheck/app/app.dart';
import 'package:jeevancheck/core/di/service_locator.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';
import 'package:jeevancheck/core/widgets/jc_navigation_widgets.dart';
import 'package:material_ui/material_ui.dart';

const List<Size> _targetResolutions = [
  Size(320, 568),
  Size(360, 800),
  Size(390, 844),
  Size(430, 932),
  Size(600, 960),
  Size(768, 1024),
  Size(1024, 768),
  Size(1280, 800),
  Size(1440, 900),
  Size(1920, 1080),
  Size(844, 390),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> pumpRouteAtSize(
    WidgetTester tester, {
    required String route,
    required Size size,
    double textScale = 1.0,
  }) async {
    await tester.binding.setSurfaceSize(size);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });

    await setupServiceLocator(
      storageOverride: InMemoryStorageService(),
      enableHardwarePlugins: false,
      scannerSimulatedDelay: Duration.zero,
    );

    await tester.pumpWidget(
      JeevanCheckApp(
        key: UniqueKey(),
        initialLocation: route,
        splashDelay: Duration.zero,
        useGoogleFonts: false,
        enforceAuthGuard: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Adaptive navigation shell across breakpoints', () {
    testWidgets(
      'shows BottomNavigation on compact, Rail on tablet, Sidebar on desktop',
      (tester) async {
        await pumpRouteAtSize(
          tester,
          route: '/home',
          size: const Size(390, 844),
        );
        expect(find.byType(JCBottomNavigation), findsOneWidget);
        expect(find.byType(JCNavigationRail), findsNothing);
        expect(find.byType(JCSidebar), findsNothing);

        await pumpRouteAtSize(
          tester,
          route: '/home',
          size: const Size(768, 1024),
        );
        expect(find.byType(JCNavigationRail), findsOneWidget);
        expect(find.byType(JCBottomNavigation), findsNothing);

        await pumpRouteAtSize(
          tester,
          route: '/home',
          size: const Size(1280, 800),
        );
        expect(find.byType(JCSidebar), findsOneWidget);
        expect(find.byType(JCNavigationRail), findsNothing);
      },
    );
  });

  group('Zero overflow across all required resolutions', () {
    for (final size in _targetResolutions) {
      testWidgets(
        'Home dashboard renders cleanly at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await pumpRouteAtSize(tester, route: '/home', size: size);
          expect(find.text("Know What's Inside."), findsOneWidget);
        },
      );
    }

    for (final route in const [
      '/onboarding',
      '/login',
      '/register',
      '/forgot-password',
      '/health-profile?setup=true',
      '/profile/health',
      '/explore',
      '/scanner',
      '/ocr/review',
      '/analysis/result/prod_choc_01',
      '/product/compare',
      '/history',
      '/saved',
      '/ingredients',
      '/ingredients/cane_sugar',
      '/complaints',
      '/expiry-checker',
      '/nyayaguide',
      '/nyayaguide/chat',
      '/voice-assistant',
      '/notifications',
      '/profile',
      '/settings',
      '/settings/privacy',
      '/settings/accessibility',
    ]) {
      testWidgets(
        'Route $route renders without overflow at 320x568 and 1440x900',
        (tester) async {
          await pumpRouteAtSize(
            tester,
            route: route,
            size: const Size(320, 568),
          );
          await pumpRouteAtSize(
            tester,
            route: route,
            size: const Size(1440, 900),
          );
        },
      );
    }

    testWidgets(
      'Product analysis supports large accessibility text scale (1.4x)',
      (tester) async {
        await pumpRouteAtSize(
          tester,
          route: '/analysis/result/prod_noodle_03',
          size: const Size(360, 800),
          textScale: 1.4,
        );
        expect(find.text('QuickBite Masala Instant Noodles'), findsOneWidget);
      },
    );
  });
}

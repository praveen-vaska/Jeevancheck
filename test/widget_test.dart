import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeevancheck/app/app.dart';
import 'package:jeevancheck/core/di/service_locator.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets(
    'JeevanCheckApp renders splash and transitions cleanly to 4-step onboarding',
    (WidgetTester tester) async {
      await setupServiceLocator(
        storageOverride: InMemoryStorageService(),
        enableHardwarePlugins: false,
        scannerSimulatedDelay: Duration.zero,
      );

      await tester.pumpWidget(
        const JeevanCheckApp(
          splashDelay: Duration(milliseconds: 50),
          useGoogleFonts: false,
        ),
      );

      expect(find.text('JeevanCheck'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Know What You Consume.'), findsOneWidget);
    },
  );
}

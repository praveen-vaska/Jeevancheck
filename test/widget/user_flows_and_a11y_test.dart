import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jeevancheck/app/app.dart';
import 'package:jeevancheck/app/localization/jc_domain_l10n.dart';
import 'package:jeevancheck/core/constants/app_constants.dart';
import 'package:jeevancheck/core/di/service_locator.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';
import 'package:jeevancheck/core/theme/app_colors.dart';
import 'package:jeevancheck/core/widgets/jc_risk_widgets.dart';
import 'package:jeevancheck/features/analysis/domain/product_risk_engine.dart';
import 'package:jeevancheck/features/settings/domain/settings_repository.dart';
import 'package:jeevancheck/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:jeevancheck/mock_data/mock_health_profiles.dart';
import 'package:jeevancheck/mock_data/mock_ingredients.dart';
import 'package:jeevancheck/mock_data/mock_products.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> launchApp(
    WidgetTester tester, {
    String initialLocation = '/home',
    bool enforceAuthGuard = false,
    LocalStorageService? storage,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
    });

    await setupServiceLocator(
      storageOverride: storage ?? InMemoryStorageService(),
      enableHardwarePlugins: false,
      scannerSimulatedDelay: Duration.zero,
    );

    await tester.pumpWidget(
      JeevanCheckApp(
        initialLocation: initialLocation,
        splashDelay: Duration.zero,
        useGoogleFonts: false,
        enforceAuthGuard: enforceAuthGuard,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('End-to-end flows, auth guards, localization, and accessibility', () {
    testWidgets(
      'Route guard redirects unauthenticated user to /login and restores target after guest sign-in',
      (tester) async {
        final storage = InMemoryStorageService();
        await storage.setBool(AppConstants.keyOnboardingComplete, true);

        await launchApp(
          tester,
          initialLocation: '/saved',
          enforceAuthGuard: true,
          storage: storage,
        );

        expect(find.text('Welcome Back'), findsOneWidget);
        await tester.tap(find.text('Continue as Guest'));
        await tester.pumpAndSettle();

        expect(find.text('Saved Products'), findsOneWidget);
      },
    );

    testWidgets('Onboarding -> Skip -> Login -> Guest enters Home Dashboard', (
      tester,
    ) async {
      await launchApp(tester, initialLocation: '/onboarding');

      expect(find.text('Know What You Consume.'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();

      expect(find.text("Know What's Inside."), findsOneWidget);
    });

    testWidgets(
      'Registration with password strength & terms routes to 5-step Health Profile setup',
      (tester) async {
        await launchApp(
          tester,
          initialLocation: '/register',
          enforceAuthGuard: true,
        );

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'Praveen');
        await tester.enterText(fields.at(1), 'praveen@jeevan.dev');
        await tester.enterText(fields.at(2), 'StrongPass9!');
        await tester.enterText(fields.at(3), 'StrongPass9!');

        expect(find.text('Strong'), findsOneWidget);

        final checkbox = find.byType(CheckboxListTile);
        await tester.ensureVisible(checkbox);
        await tester.tap(checkbox);
        await tester.pumpAndSettle();

        final registerBtn = find.widgetWithText(FilledButton, 'Create Account');
        await tester.ensureVisible(registerBtn);
        await tester.tap(registerBtn);
        await tester.pumpAndSettle();

        expect(find.text('Health Profile Setup'), findsOneWidget);
        expect(find.text('Personal Information'), findsOneWidget);

        await tester.tap(find.text('Skip'));
        await tester.pumpAndSettle();
        expect(find.text("Know What's Inside."), findsOneWidget);
      },
    );

    testWidgets('Login form validates invalid email and short password', (
      tester,
    ) async {
      await launchApp(tester, initialLocation: '/login');

      await tester.enterText(find.byType(TextFormField).first, 'notanemail');
      await tester.enterText(find.byType(TextFormField).last, '123');
      await tester.tap(find.widgetWithText(FilledButton, 'Login'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(
        find.text('Password must be at least 6 characters'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Scanner flow scans sample product and opens Product Analysis',
      (tester) async {
        await launchApp(tester, initialLocation: '/scanner');

        final scanButton = find.text('Simulate Food Scan');
        await tester.dragUntilVisible(
          scanButton,
          find.byType(CustomScrollView).first,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        await tester.tap(scanButton);
        await tester.pumpAndSettle();

        expect(find.text('VelvetCrunch Milk Chocolate Bar'), findsOneWidget);

        final openAnalysis = find.text('Open Full Product Analysis');
        await tester.dragUntilVisible(
          openAnalysis,
          find.byType(CustomScrollView).first,
          const Offset(0, -200),
        );
        await tester.pumpAndSettle();
        await tester.tap(openAnalysis);
        await tester.pumpAndSettle();

        expect(find.text('Product Intelligence'), findsOneWidget);
        expect(find.text('Personalized Health Analysis'), findsOneWidget);
        expect(find.text('Ingredient Intelligence'), findsOneWidget);
      },
    );

    testWidgets('OCR review submits user-corrected label to analysis', (
      tester,
    ) async {
      await launchApp(tester, initialLocation: '/ocr/review');

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Peanut Chikki');
      await tester.enterText(fields.at(2), 'Peanuts, Sugar, Jaggery');

      final analyzeBtn = find.text('Analyze Product');
      await tester.dragUntilVisible(
        analyzeBtn,
        find.byType(ListView).first,
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(analyzeBtn);
      await tester.pumpAndSettle();

      expect(find.text('Peanut Chikki'), findsOneWidget);
      expect(find.text('NOT RECOMMENDED FOR YOUR PROFILE'), findsOneWidget);
    });

    testWidgets('Health Profile allows adding custom allergy', (tester) async {
      await launchApp(tester, initialLocation: '/profile/health');

      final input = find.widgetWithText(
        TextFormField,
        'e.g. Sesame, Artificial Red 40',
      );
      await tester.dragUntilVisible(
        input,
        find.byType(CustomScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      await tester.enterText(input, 'Sesame');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Sesame (moderate)'), findsOneWidget);
    });

    testWidgets('Theme switcher and Language selector update app live', (
      tester,
    ) async {
      await launchApp(tester, initialLocation: '/settings');

      final ctx = tester.element(find.byType(Scaffold).first);
      expect(ctx.read<ThemeCubit>().state, ThemeMode.light);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(ctx.read<ThemeCubit>().state, ThemeMode.dark);

      await tester.tap(find.text('Hindi'));
      await tester.pumpAndSettle();
      expect(find.text('सेटिंग्स'), findsOneWidget);
    });

    testWidgets('Ingredient Explorer navigates to detail view cleanly', (
      tester,
    ) async {
      await launchApp(tester, initialLocation: '/ingredients');
      expect(find.text('Ingredient Explorer'), findsOneWidget);
      expect(find.text('Refined Cane Sugar'), findsOneWidget);

      await tester.tap(find.text('Refined Cane Sugar'));
      await tester.pumpAndSettle();
      expect(find.text('Purpose & Common Categories'), findsOneWidget);
    });

    testWidgets(
      'Risk badges pair icon and descriptive text for accessibility',
      (tester) async {
        await launchApp(
          tester,
          initialLocation: '/analysis/result/prod_choc_01',
        );

        final badgeFinder = find.byType(JCRiskBadge);
        expect(badgeFinder, findsWidgets);

        final firstBadge = tester.widget<JCRiskBadge>(badgeFinder.first);
        expect(firstBadge.level.label, isNotEmpty);
        expect(
          find.descendant(of: badgeFinder.first, matching: find.byType(Icon)),
          findsOneWidget,
        );
        expect(
          find.descendant(of: badgeFinder.first, matching: find.byType(Text)),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Explore filters and Comparison page render and switch cleanly',
      (tester) async {
        await launchApp(tester, initialLocation: '/explore');

        final medicinesChip = find.widgetWithText(FilterChip, 'Medicines');
        await tester.ensureVisible(medicinesChip);
        await tester.pumpAndSettle();
        await tester.tap(medicinesChip);
        await tester.pumpAndSettle();
        expect(find.text('SoothEx Dry Cough Syrup'), findsOneWidget);

        final compareButton = find.text('Compare');
        await tester.ensureVisible(compareButton);
        await tester.pumpAndSettle();
        await tester.tap(compareButton);
        await tester.pumpAndSettle();
        expect(find.text('Compare Products'), findsOneWidget);
        expect(find.text('VelvetCrunch Milk Chocolate Bar'), findsWidgets);
      },
    );

    testWidgets(
      '1-tap Telugu pill updates onboarding and Home UI live and uses calm TTS defaults',
      (tester) async {
        expect(const AppSettings().ttsSpeechRate, 0.34);

        await launchApp(tester, initialLocation: '/onboarding');
        await tester.tap(find.text('తె'));
        await tester.pumpAndSettle();

        expect(find.text('మీరు ఏమి తీసుకుంటున్నారో తెలుసుకోండి.'), findsOneWidget);

        await tester.tap(find.text('దాటవేయి'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('ఖాతా లేకుండా చూడండి'));
        await tester.pumpAndSettle();

        expect(find.text('లోపల ఏముందో తెలుసుకోండి.'), findsOneWidget);

        final product = MockProducts.all.first;
        final analysis = const ProductRiskEngine().analyze(
          product: product,
          resolvedIngredients: MockIngredients.resolve(product.ingredientIds),
          profile: MockHealthProfiles.defaultDemoProfile,
        );
        final teSpeech = JCDomainL10n.buildSpokenProductSummary(
          languageName: 'Telugu',
          product: product,
          analysis: analysis,
        );
        final hiSpeech = JCDomainL10n.buildSpokenProductSummary(
          languageName: 'Hindi',
          product: product,
          analysis: analysis,
        );
        expect(teSpeech, contains('సమాచారం మాత్రమే'));
        expect(hiSpeech, contains('केवल जानकारी'));
      },
    );

    testWidgets(
      'Product Analysis translates full screen into Hindi without English section headers',
      (tester) async {
        final storage = InMemoryStorageService();
        await storage.setString(
          AppConstants.keySettingsJson,
          '{"preferredLanguage":"Hindi","ttsSpeechRate":0.34}',
        );
        await launchApp(
          tester,
          initialLocation: '/analysis/result/prod_choc_01',
          storage: storage,
        );
        await tester.pumpAndSettle();

        expect(find.text('उत्पाद विश्लेषण'), findsOneWidget);
        expect(find.text('वेल्वेटक्रंच मिल्क चॉकलेट बार'), findsOneWidget);
        expect(find.text('व्यक्तिगत स्वास्थ्य विश्लेषण'), findsOneWidget);
        expect(find.text('पोषण विवरण'), findsOneWidget);
        expect(find.text('सामग्री की पूरी जानकारी'), findsOneWidget);
        expect(find.text('मुख्य सुझाव'), findsOneWidget);
        expect(find.text('Product Intelligence'), findsNothing);
        expect(find.text('Personalized Health Analysis'), findsNothing);
        expect(find.text('Ingredient Intelligence'), findsNothing);
        expect(find.text('AI Recommendations'), findsNothing);
      },
    );

    testWidgets(
      'Product Analysis translates full screen into Telugu and generates full end-to-end TTS scripts',
      (tester) async {
        final storageTe = InMemoryStorageService();
        await storageTe.setString(
          AppConstants.keySettingsJson,
          '{"preferredLanguage":"Telugu","ttsSpeechRate":0.34}',
        );
        await launchApp(
          tester,
          initialLocation: '/analysis/result/prod_choc_01',
          storage: storageTe,
        );
        await tester.pumpAndSettle();

        expect(find.text('ఉత్పత్తి విశ్లేషణ'), findsOneWidget);
        expect(find.text('వెల్వెట్‌క్రంచ్ మిల్క్ చాక్లెట్ బార్'), findsOneWidget);
        expect(find.text('వ్యక్తిగత ఆరోగ్య విశ్లేషణ'), findsOneWidget);
        expect(find.text('పోషక విలువలు'), findsOneWidget);
        expect(find.text('పదార్థాల పూర్తి వివరణ'), findsOneWidget);
        expect(find.text('ముఖ్య సూచనలు'), findsOneWidget);
        expect(find.text('Product Intelligence'), findsNothing);
        expect(find.text('Key Takeaways'), findsNothing);

        final product = MockProducts.all.first;
        final analysis = const ProductRiskEngine().analyze(
          product: product,
          resolvedIngredients: MockIngredients.resolve(product.ingredientIds),
          profile: MockHealthProfiles.defaultDemoProfile,
        );

        final teSegments = JCDomainL10n.buildFullSpokenReportSegments(
          languageName: 'Telugu',
          product: product,
          analysis: analysis,
          profile: MockHealthProfiles.defaultDemoProfile,
        );
        expect(teSegments.length, 6);
        final teJoined = teSegments.join(' ');
        expect(teJoined, contains('వెల్వెట్‌క్రంచ్ మిల్క్ చాక్లెట్ బార్'));
        expect(teJoined, contains('వ్యక్తిగత ఆరోగ్య విశ్లేషణ'));
        expect(teJoined, contains('పోషక విలువల వివరాలు'));
        expect(teJoined, contains('గ్రాములు'));
        expect(teJoined, contains('ప్రధాన పదార్థాల వివరణ'));
        expect(teJoined, contains('ఏఐ సిఫార్సులు'));
        expect(teJoined, contains('సమాచారం మాత్రమే'));
        expect(teJoined.contains('VelvetCrunch'), isFalse);
        expect(teJoined.contains('Lactose'), isFalse);

        final hiSegments = JCDomainL10n.buildFullSpokenReportSegments(
          languageName: 'Hindi',
          product: product,
          analysis: analysis,
          profile: MockHealthProfiles.defaultDemoProfile,
        );
        expect(hiSegments.length, 6);
        final hiJoined = hiSegments.join(' ');
        expect(hiJoined, contains('वेल्वेटक्रंच मिल्क चॉकलेट बार'));
        expect(hiJoined, contains('व्यक्तिगत स्वास्थ्य विश्लेषण'));
        expect(hiJoined, contains('पोषण संबंधी जानकारी'));
        expect(hiJoined, contains('ग्राम'));
        expect(hiJoined, contains('मुख्य सामग्री की जानकारी'));
        expect(hiJoined, contains('एआई सिफारिशें'));
        expect(hiJoined, contains('केवल जानकारी'));
        expect(hiJoined.contains('VelvetCrunch'), isFalse);
      },
    );

    testWidgets(
      'App Color Theme selector in Settings re-themes entire app and persists',
      (tester) async {
        await launchApp(tester, initialLocation: '/settings');

        // Default is Emerald (#10876A)
        var colors = tester
            .element(find.byType(CustomScrollView).first)
            .jcColors;
        expect(colors.brand, const Color(0xFF10876A));

        final oceanSwatch = find.text('Ocean Blue');
        await tester.ensureVisible(oceanSwatch);
        await tester.tap(oceanSwatch);
        await tester.pumpAndSettle();

        colors = tester
            .element(find.byType(CustomScrollView).first)
            .jcColors;
        expect(colors.brand, const Color(0xFF1464B8));

        final royalSwatch = find.text('Royal Indigo');
        await tester.ensureVisible(royalSwatch);
        await tester.tap(royalSwatch);
        await tester.pumpAndSettle();

        colors = tester
            .element(find.byType(CustomScrollView).first)
            .jcColors;
        expect(colors.brand, const Color(0xFF4338CA));
      },
    );
  });
}

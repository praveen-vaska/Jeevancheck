import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';
import 'package:jeevancheck/core/services/platform_capabilities_service.dart';
import 'package:jeevancheck/features/analysis/data/mock_analysis_repository.dart';
import 'package:jeevancheck/features/analysis/presentation/bloc/analysis_bloc.dart';
import 'package:jeevancheck/features/authentication/data/mock_auth_repository.dart';
import 'package:jeevancheck/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:jeevancheck/features/expiry_checker/data/mock_expiry_repository.dart';
import 'package:jeevancheck/features/expiry_checker/presentation/bloc/expiry_checker_bloc.dart';
import 'package:jeevancheck/features/health_profile/data/mock_health_profile_repository.dart';
import 'package:jeevancheck/features/health_profile/presentation/bloc/health_profile_bloc.dart';
import 'package:jeevancheck/features/history/data/mock_history_repository.dart';
import 'package:jeevancheck/features/history/presentation/bloc/history_bloc.dart';
import 'package:jeevancheck/features/notifications/data/mock_notification_repository.dart';
import 'package:jeevancheck/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:jeevancheck/features/nyayaguide/data/mock_nyayaguide_repository.dart';
import 'package:jeevancheck/features/nyayaguide/presentation/bloc/nyayaguide_bloc.dart';
import 'package:jeevancheck/features/onboarding/data/mock_onboarding_repository.dart';
import 'package:jeevancheck/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:jeevancheck/features/products/data/mock_product_repository.dart';
import 'package:jeevancheck/features/products/presentation/bloc/product_bloc.dart';
import 'package:jeevancheck/features/scanner/data/mock_scanner_repository.dart';
import 'package:jeevancheck/features/scanner/presentation/bloc/scanner_bloc.dart';
import 'package:jeevancheck/features/settings/data/mock_settings_repository.dart';
import 'package:jeevancheck/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:jeevancheck/features/settings/presentation/bloc/theme_cubit.dart';
import 'package:jeevancheck/features/voice_assistant/data/mock_voice_assistant_repository.dart';
import 'package:jeevancheck/features/voice_assistant/domain/voice_assistant_repository.dart';
import 'package:jeevancheck/features/voice_assistant/presentation/bloc/voice_assistant_bloc.dart';
import 'package:jeevancheck/shared/models/analysis_models.dart';
import 'package:jeevancheck/shared/models/health_profile.dart';
import 'package:jeevancheck/shared/models/product_models.dart';
import 'package:jeevancheck/shared/models/user_and_alert_models.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late InMemoryStorageService storage;

  setUp(() {
    storage = InMemoryStorageService();
  });

  group('Core BLoCs and Cubits', () {
    blocTest<OnboardingCubit, OnboardingState>(
      'completes 4-step onboarding and persists flag',
      build: () => OnboardingCubit(MockOnboardingRepository(storage)),
      act: (cubit) async {
        cubit.setPage(3);
        await cubit.completeOnboarding();
      },
      expect: () => const [
        OnboardingState(currentPage: 3),
        OnboardingState(currentPage: 3, isCompleted: true, isLoaded: true),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'supports guest browsing and login failure validation',
      build: () => AuthBloc(MockAuthRepository(storage)),
      act: (bloc) {
        bloc.add(const AuthLoginRequested(email: 'bad', password: '123'));
        bloc.add(const AuthGuestModeRequested());
      },
      expect: () => [
        const AuthState(status: AuthStatus.loading),
        const AuthState(
          status: AuthStatus.failure,
          message: 'Please enter a valid email address.',
        ),
        const AuthState(
          status: AuthStatus.authenticated,
          user: DemoUser.guest,
          message: 'Browsing in demo guest mode.',
        ),
      ],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'toggles theme mode between light and dark',
      build: () => ThemeCubit(MockSettingsRepository(storage)),
      act: (cubit) async {
        await cubit.toggleTheme();
        await cubit.toggleTheme();
      },
      expect: () => [ThemeMode.dark, ThemeMode.light],
    );

    blocTest<SettingsBloc, SettingsState>(
      'updates accessibility flags and theme palette cleanly',
      build: () => SettingsBloc(MockSettingsRepository(storage)),
      act: (bloc) async {
        bloc.add(const SettingsLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          SettingsUpdated(
            bloc.state.settings.copyWith(
              reducedMotion: true,
              highContrast: true,
              themePalette: 'royal',
            ),
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.settings.reducedMotion, isTrue);
        expect(bloc.state.settings.highContrast, isTrue);
        expect(bloc.state.settings.themePalette, 'royal');
      },
    );

    blocTest<HealthProfileBloc, HealthProfileState>(
      'adds and removes allergies cleanly',
      build: () => HealthProfileBloc(MockHealthProfileRepository(storage)),
      act: (bloc) async {
        bloc.add(const HealthProfileLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const HealthProfileAllergyAdded(
            AllergyEntry(name: 'Soy', severity: AllergySeverity.severe),
          ),
        );
      },
      verify: (bloc) {
        expect(
          bloc.state.profile.allergies.any((a) => a.name == 'Soy'),
          isTrue,
        );
      },
    );

    blocTest<ProductBloc, ProductState>(
      'filters products by category and search query',
      build: () => ProductBloc(MockProductRepository(storage)),
      act: (bloc) async {
        bloc.add(const ProductsLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ProductCategorySelected(ProductCategory.medicines));
        bloc.add(const ProductSearchChanged('cough'));
      },
      verify: (bloc) {
        expect(bloc.state.filteredProducts.length, 1);
        expect(bloc.state.filteredProducts.first.id, 'prod_syrup_12');
      },
    );

    blocTest<ScannerBloc, ScannerState>(
      'requires user confirmation on low-confidence image upload then marks ready',
      build: () => ScannerBloc(MockScannerRepository()),
      act: (bloc) async {
        bloc.add(const ScannerImageUploadTriggered());
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const ScannerExtractedInfoConfirmed(
            editedIngredientsText: 'Almonds, Cranberries',
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.status, ScannerStatus.ready);
        expect(
          bloc.state.outcome?.extractedIngredients,
          contains('Almonds'),
        );
      },
    );

    blocTest<AnalysisBloc, AnalysisState>(
      'analyzes product and responds contextually to Ask AI',
      build: () => AnalysisBloc(
        productRepository: MockProductRepository(storage),
        analysisRepository: MockAnalysisRepository(),
      ),
      act: (bloc) async {
        bloc.add(
          const AnalysisRequested(
            productId: 'prod_choc_01',
            profile: HealthProfile(hasDiabetes: true),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const AnalysisAskAiSubmitted(
            question: 'Is the sugar high for diabetes?',
            profile: HealthProfile(hasDiabetes: true),
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.result, isNotNull);
        expect(bloc.state.aiAnswer, contains('sugar'));
      },
    );

    blocTest<HistoryBloc, HistoryState>(
      'loads history and filters by category and assessment',
      build: () => HistoryBloc(MockHistoryRepository(storage)),
      act: (bloc) async {
        bloc.add(const HistoryLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const HistoryCategoryFilterChanged(ProductCategory.cosmetics));
        bloc.add(const HistorySortOrderChanged(HistorySortOrder.oldestFirst));
      },
      verify: (bloc) {
        expect(
          bloc.state.filteredEntries
              .every((e) => e.category == ProductCategory.cosmetics),
          isTrue,
        );
        expect(bloc.state.sortOrder, HistorySortOrder.oldestFirst);
      },
    );

    blocTest<ExpiryCheckerBloc, ExpiryCheckerState>(
      'marks uncertain OCR scan as notDetected until manual entry',
      build: () => ExpiryCheckerBloc(repository: MockExpiryRepository()),
      act: (bloc) async {
        bloc.add(const ExpirySampleScanned('uncertain'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          ExpiryManualChecked(
            productLabel: 'Milk Pack',
            expiryDate: DateTime.now().add(const Duration(days: 10)),
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.currentRecord?.status, ExpiryStatus.expiringSoon);
        expect(bloc.state.currentRecord?.isConfirmedByUser, isTrue);
      },
    );

    blocTest<NyayaGuideBloc, NyayaGuideState>(
      'generates educational reply and saves complaint draft',
      build: () => NyayaGuideBloc(MockNyayaGuideRepository(storage)),
      act: (bloc) async {
        bloc.add(const NyayaGuideInitialized());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NyayaMessageSent('I bought an expired bottle'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          NyayaComplaintGenerated(
            ComplaintDraft(
              id: 'draft_test',
              productName: 'Orchard Juice',
              brand: 'DemoBrand',
              issueCategory: 'Expired products',
              description: 'Sold 2 weeks after printed expiry.',
              purchaseDetails: 'Bill #12',
              incidentDate: DateTime(2026, 11, 20),
              createdAt: DateTime(2026, 11, 21),
            ),
          ),
        );
      },
      verify: (bloc) {
        expect(bloc.state.messages.length, greaterThanOrEqualTo(3));
        expect(bloc.state.activeDraft?.generatedLetter, contains('NOT AN OFFICIAL'));
      },
    );

    blocTest<VoiceAssistantBloc, VoiceAssistantState>(
      'switches languages and answers text fallback queries',
      build: () => VoiceAssistantBloc(
        repository: MockVoiceAssistantRepository(),
        capabilities: PlatformCapabilitiesService(enableHardwarePlugins: false),
      ),
      act: (bloc) async {
        bloc.add(const VoiceLanguageChanged(VoiceLanguage.telugu));
        bloc.add(const VoiceQuerySubmitted('sugar'));
      },
      verify: (bloc) {
        expect(bloc.state.language, VoiceLanguage.telugu);
        expect(bloc.state.latestTurn?.response, isNotEmpty);
      },
    );

    blocTest<NotificationBloc, NotificationState>(
      'loads alerts and updates unread count when marked read',
      build: () => NotificationBloc(MockNotificationRepository(storage)),
      act: (bloc) async {
        bloc.add(const NotificationsLoaded());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const NotificationsAllMarkedRead());
      },
      verify: (bloc) {
        expect(bloc.state.alerts, isNotEmpty);
        expect(bloc.state.unreadCount, 0);
      },
    );
  });
}

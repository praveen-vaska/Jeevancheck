import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeevancheck/app/localization/jc_domain_l10n.dart';
import 'package:jeevancheck/core/constants/app_constants.dart';
import 'package:jeevancheck/core/network/api_client.dart';
import 'package:jeevancheck/core/network/network_info.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';
import 'package:jeevancheck/core/services/offline_cache_service.dart';
import 'package:jeevancheck/core/services/platform_capabilities_service.dart';
import 'package:jeevancheck/core/services/secure_storage_service.dart';
import 'package:jeevancheck/features/analysis/data/api_analysis_repository.dart';
import 'package:jeevancheck/features/authentication/data/firebase_auth_repository.dart';
import 'package:jeevancheck/mock_data/mock_health_profiles.dart';
import 'package:jeevancheck/shared/models/product_models.dart';

void main() {
  group('Auth repository, offline cache, and network error mapping', () {
    test('registers user, prevents duplicate email, verifies login and logout', () async {
      final storage = InMemoryStorageService();
      final secure = InMemorySecureStorageService();
      final repo = JeevanCheckAuthRepository(
        storage: storage,
        secureStorage: secure,
      );

      final user = await repo.register(
        name: 'Praveen',
        email: 'praveen@test.dev',
        password: 'Password123!',
      );
      expect(user.name, 'Praveen');
      expect(
        await secure.read(AppConstants.keyAuthIdToken),
        isNotNull,
      );

      await expectLater(
        () => repo.register(
          name: 'Praveen Duplicate',
          email: 'praveen@test.dev',
          password: 'Password123!',
        ),
        throwsA(isA<FormatException>()),
      );

      await repo.logout();
      expect(await repo.getCurrentUser(), isNull);
      expect(await secure.read(AppConstants.keyAuthIdToken), isNull);

      await expectLater(
        () => repo.login(email: 'praveen@test.dev', password: 'wrongpass'),
        throwsA(isA<FormatException>()),
      );

      final loggedIn = await repo.login(
        email: 'praveen@test.dev',
        password: 'Password123!',
      );
      expect(loggedIn.email, 'praveen@test.dev');
    });

    test('OfflineCacheService stores analyses and pending queue items', () async {
      final storage = InMemoryStorageService();
      final cache = OfflineCacheService(storage);

      await cache.cacheAnalysisJson('prod_1', {'verdict': 'CAUTION'});
      final cached = await cache.getCachedAnalysisJson('prod_1');
      expect(cached?['verdict'], 'CAUTION');

      await cache.enqueuePendingRequest(
        type: 'scan',
        payload: {'product_name': 'Chikki'},
      );
      final queue = await cache.getPendingRequests();
      expect(queue.length, 1);

      await cache.clearPendingRequest(queue.first['id'] as String);
      expect(await cache.getPendingRequests(), isEmpty);
    });

    test('ApiClient.mapDioError produces user-friendly messages', () {
      final timeoutErr = DioException(
        requestOptions: RequestOptions(path: '/analysis'),
        type: DioExceptionType.receiveTimeout,
      );
      final mappedTimeout = ApiClient.mapDioError(timeoutErr);
      expect(mappedTimeout.code, 'timeout');

      final rateLimitErr = DioException(
        requestOptions: RequestOptions(path: '/analysis'),
        response: Response(
          requestOptions: RequestOptions(path: '/analysis'),
          statusCode: 429,
        ),
        type: DioExceptionType.badResponse,
      );
      expect(ApiClient.mapDioError(rateLimitErr).code, 'rate_limited');
    });

    test('TTS sentence splitter keeps chunks <= 190 chars without dropping content', () {
      const longParagraph =
          'JeevanCheck full product analysis. Crispy Peanut Chikki contains roasted peanuts, refined sugar, liquid glucose, sesame seeds, cardamom powder, clarified butter, salt, and permitted antioxidants. Overall verdict: Use with caution due to sugar and peanut content. Please consult your healthcare provider for personal dietary thresholds.';
      final chunks = PlatformCapabilitiesService.splitIntoNaturalSentences(
        longParagraph,
        maxChars: 190,
      );
      expect(chunks.length, greaterThanOrEqualTo(2));
      for (final c in chunks) {
        expect(c.length, lessThanOrEqualTo(190));
      }
      expect(chunks.join(' '), contains('clarified butter'));
      expect(chunks.join(' '), contains('dietary thresholds.'));
    });

    test('ApiAnalysisRepository merges full AI fields and speaks ALL ingredients without 5-item cap', () async {
      final storage = InMemoryStorageService();
      final cache = OfflineCacheService(storage);
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            if (options.path == '/analysis') {
              handler.resolve(
                Response(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'id': 'an_1',
                    'product_name': 'Festival Mix',
                    'category': 'food',
                    'verdict': 'CAUTION',
                    'product_summary': 'Detailed AI summary of the festival mix.',
                    'data_completeness_pct': 92,
                    'nutrition_interpretation': 'Moderate energy density with 22g carbs.',
                    'ingredient_explanations': [
                      for (int i = 1; i <= 7; i++)
                        {
                          'name': 'Custom Ingredient $i',
                          'purpose': 'Flavor base $i',
                          'explanation': 'Plain explanation for ingredient $i.',
                          'considerations': <String>[],
                          'confidence': 'high',
                        },
                    ],
                    'potential_concerns': ['Contains added sweeteners'],
                    'suggested_actions': ['Check portion size carefully'],
                    'questions_for_professional': ['Does 22g carbs fit my diet?'],
                    'evidence_references': ['Label + Gemini AI'],
                    'ai_provider_used': 'gemini',
                  },
                ),
              );
              return;
            }
            handler.next(options);
          },
        ),
      );

      final repo = ApiAnalysisRepository(
        apiClient: ApiClient(
          secureStorage: InMemorySecureStorageService(),
          networkInfo: StaticNetworkInfo(connected: true),
          dio: dio,
        ),
        networkInfo: StaticNetworkInfo(connected: true),
        cacheService: cache,
      );

      final customProduct = Product(
        id: 'scan_1',
        name: 'Festival Mix',
        brand: 'Local Brand',
        category: ProductCategory.food,
        visualShape: ProductVisualShape.trailMixPouch,
        barcode: '',
        summary: 'Packaged snack',
        ingredientIds: const [],
        rawIngredientLabels: [
          for (int i = 1; i <= 7; i++) 'Custom Ingredient $i',
        ],
        additives: const [],
        nutrition: const NutritionFacts(
          servingSizeText: '40g',
          caloriesPerServing: 180,
          carbsPerServingG: 22,
          sugarPerServingG: 8,
        ),
        dataSource: 'JeevanCheck AI Vision',
        lastUpdated: DateTime(2026, 12, 22),
        verificationStatus: DataVerificationStatus.communityUnverified,
        ocrConfidence: 0.94,
      );

      final result = await repo.analyzeProduct(
        product: customProduct,
        profile: MockHealthProfiles.defaultDemoProfile,
      );

      expect(result.aiProviderUsed, 'gemini');
      expect(result.nutritionInterpretation, contains('22g carbs'));
      expect(result.aiIngredients.length, 7);
      expect(result.suggestedActions, contains('Check portion size carefully'));
      expect(result.questionsForProfessional, contains('Does 22g carbs fit my diet?'));

      final segments = JCDomainL10n.buildFullSpokenReportSegments(
        languageName: 'English',
        product: customProduct,
        analysis: result,
        profile: MockHealthProfiles.defaultDemoProfile,
        resolvedIngredients: result.aiIngredients,
      );
      final spoken = segments.join(' ');
      expect(spoken, contains('Carbohydrates 22 grams'));
      expect(spoken, contains('Custom Ingredient 7'));
      expect(spoken, contains('Check portion size carefully'));
      expect(spoken, contains('Does 22g carbs fit my diet?'));
    });
  });
}

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeevancheck/core/constants/app_constants.dart';
import 'package:jeevancheck/core/network/api_client.dart';
import 'package:jeevancheck/core/services/local_storage_service.dart';
import 'package:jeevancheck/core/services/offline_cache_service.dart';
import 'package:jeevancheck/core/services/secure_storage_service.dart';
import 'package:jeevancheck/features/authentication/data/firebase_auth_repository.dart';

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
  });
}

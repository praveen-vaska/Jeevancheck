import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../services/secure_storage_service.dart';

typedef TokenRefreshCallback = Future<String?> Function();

class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor({
    required this._secureStorage,
    this.onRefreshToken,
    this.onUnauthorized,
  });

  final SecureStorageService _secureStorage;
  final TokenRefreshCallback? onRefreshToken;
  final void Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _secureStorage.read(AppConstants.keyAuthIdToken);
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && onRefreshToken != null) {
      final refreshed = await onRefreshToken!();
      if (refreshed != null && refreshed.isNotEmpty) {
        await _secureStorage.write(AppConstants.keyAuthIdToken, refreshed);
        final request = err.requestOptions;
        request.headers['Authorization'] = 'Bearer $refreshed';
        try {
          final dio = Dio(BaseOptions(baseUrl: request.baseUrl));
          final retryResponse = await dio.fetch<dynamic>(request);
          return handler.resolve(retryResponse);
        } catch (_) {
          // Fall through to unauthorized callback.
        }
      }
      onUnauthorized?.call();
    }
    handler.next(err);
  }
}

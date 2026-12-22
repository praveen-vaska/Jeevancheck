import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../config/app_env.dart';
import '../errors/app_failure.dart';
import '../services/secure_storage_service.dart';
import 'api_interceptors.dart';
import 'network_info.dart';

class ApiClient {
  ApiClient({
    required SecureStorageService secureStorage,
    required this._networkInfo,
    Dio? dio,
    TokenRefreshCallback? onRefreshToken,
    void Function()? onUnauthorized,
  }) : _usesCustomDio = dio != null {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: AppEnv.apiBaseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 25),
            sendTimeout: const Duration(seconds: 20),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

    _dio.interceptors.add(
      AuthTokenInterceptor(
        secureStorage: secureStorage,
        onRefreshToken: onRefreshToken,
        onUnauthorized: onUnauthorized,
      ),
    );

    if (kDebugMode && AppEnv.isDevelopment) {
      _dio.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
          compact: true,
        ),
      );
    }
  }

  late final Dio _dio;
  final NetworkInfo _networkInfo;
  final bool _usesCustomDio;
  bool _probedLocalHosts = false;

  String get currentBaseUrl => _dio.options.baseUrl;

  void setBaseUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    final target = trimmed.isEmpty ? AppEnv.apiBaseUrl : trimmed;
    if (target != AppEnv.apiBaseUrl) {
      _probedLocalHosts = true;
    }
    _dio.options.baseUrl = target;
  }

  /// Checks `/health` on the configured backend root URL.
  Future<bool> checkHealth({String? baseUrlOverride}) async {
    if (!await _networkInfo.isConnected) return false;
    final raw = (baseUrlOverride?.trim().isNotEmpty ?? false)
        ? baseUrlOverride!.trim()
        : _dio.options.baseUrl;
    final uri = Uri.tryParse(raw);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;
    final healthUri = uri.replace(
      path: '/health',
      query: null,
      fragment: null,
    );
    try {
      final probe = Dio(
        BaseOptions(
          connectTimeout: const Duration(milliseconds: 2500),
          receiveTimeout: const Duration(milliseconds: 2500),
        ),
      );
      final resp = await probe.get<Map<String, dynamic>>(healthUri.toString());
      return resp.statusCode == 200 && resp.data?['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  Future<void> _resolveLocalDevHostIfNeeded() async {
    if (_usesCustomDio ||
        _probedLocalHosts ||
        _dio.options.baseUrl != AppEnv.apiBaseUrl) {
      return;
    }
    _probedLocalHosts = true;
    final results = await Future.wait([
      checkHealth(baseUrlOverride: AppEnv.apiBaseUrl),
      checkHealth(baseUrlOverride: 'http://127.0.0.1:8000/api/v1'),
    ]);
    if (!results[0] && results[1]) {
      _dio.options.baseUrl = 'http://127.0.0.1:8000/api/v1';
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    await _ensureConnected();
    await _resolveLocalDevHostIfNeeded();
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ApiFailureException(mapDioError(e));
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Duration? receiveTimeout,
    Duration? sendTimeout,
  }) async {
    await _ensureConnected();
    await _resolveLocalDevHostIfNeeded();
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: (receiveTimeout != null || sendTimeout != null)
            ? Options(receiveTimeout: receiveTimeout, sendTimeout: sendTimeout)
            : null,
      );
    } on DioException catch (e) {
      throw ApiFailureException(mapDioError(e));
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
  }) async {
    await _ensureConnected();
    try {
      return await _dio.put<T>(path, data: data);
    } on DioException catch (e) {
      throw ApiFailureException(mapDioError(e));
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    await _ensureConnected();
    try {
      return await _dio.delete<T>(path);
    } on DioException catch (e) {
      throw ApiFailureException(mapDioError(e));
    }
  }

  Future<void> _ensureConnected() async {
    if (!await _networkInfo.isConnected) {
      throw const ApiFailureException(
        AppFailure(
          code: 'no_internet',
          message:
              'No internet connection detected. Check your network and try again.',
        ),
      );
    }
  }

  static AppFailure mapDioError(DioException error) {
    final status = error.response?.statusCode;
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return const AppFailure(
        code: 'timeout',
        message: 'The server took too long to respond. Please retry.',
      );
    }
    if (status == 401) {
      return const AppFailure(
        code: 'unauthorized',
        message: 'Your session expired. Please sign in again.',
        isRecoverable: false,
      );
    }
    if (status == 404) {
      return const AppFailure(
        code: 'not_found',
        message: 'Requested product or record was not found.',
      );
    }
    if (status == 429) {
      return const AppFailure(
        code: 'rate_limited',
        message: 'Too many requests right now. Please wait a moment and retry.',
      );
    }
    if (status != null && status >= 500) {
      return const AppFailure(
        code: 'server_unavailable',
        message:
            'Our analysis service is temporarily unavailable. Please try again shortly.',
      );
    }
    final detail = error.response?.data is Map<String, dynamic>
        ? (error.response!.data as Map<String, dynamic>)['detail']?.toString()
        : null;
    return AppFailure(
      code: 'network_error',
      message: detail ?? 'Unable to reach the server. Please check connection.',
    );
  }
}

class ApiFailureException implements Exception {
  const ApiFailureException(this.failure);

  final AppFailure failure;

  @override
  String toString() => failure.message;
}

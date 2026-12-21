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
  }) {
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

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    await _ensureConnected();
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
  }) async {
    await _ensureConnected();
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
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

// lib/core/network/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

const _baseUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8080/api/v1', // Android emulator → localhost
);

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: _baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json'},
  ));

  dio.interceptors.add(AuthInterceptor(ref));
  dio.interceptors.add(LogInterceptor(
    requestBody: true,
    responseBody: true,
    error: true,
    logPrint: (o) => debugPrint(o.toString()),
  ));

  return dio;
});

// ── Auth interceptor – attaches JWT + handles 401 token refresh ──────────────
class AuthInterceptor extends Interceptor {
  final Ref _ref;
  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  AuthInterceptor(this._ref);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header for public endpoints
    if (_isPublic(options.path)) return handler.next(options);

    final token = await _storage.read(key: _accessKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // Attempt silent refresh
      try {
        final refreshToken = await _storage.read(key: _refreshKey);
        if (refreshToken == null) return handler.reject(err);

        final refreshDio = Dio(BaseOptions(baseUrl: _baseUrl));
        final res = await refreshDio.post('/auth/refresh', data: {
          'refreshToken': refreshToken,
        });

        final newAccess = res.data['accessToken'] as String;
        final newRefresh = res.data['refreshToken'] as String;

        await _storage.write(key: _accessKey, value: newAccess);
        await _storage.write(key: _refreshKey, value: newRefresh);

        // Retry original request
        err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
        final retryResp =
            await _ref.read(dioProvider).fetch(err.requestOptions);
        return handler.resolve(retryResp);
      } catch (_) {
        // Refresh failed → force logout
        await _storage.deleteAll();
        // Navigation handled by router redirect
        return handler.reject(err);
      }
    }
    handler.next(err);
  }

  bool _isPublic(String path) =>
      path.contains('/auth/') ||
      path.contains('/restaurants') && !path.contains('/me') ||
      path.contains('/categories');
}

// ── Token helpers ─────────────────────────────────────────────────────────────
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  static Future<void> save({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  static Future<String?> getAccess() => _storage.read(key: _accessKey);
  static Future<String?> getRefresh() => _storage.read(key: _refreshKey);
  static Future<void> clear() => _storage.deleteAll();
  static Future<bool> hasToken() async =>
      (await _storage.read(key: _accessKey)) != null;
}

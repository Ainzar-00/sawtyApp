import 'package:dio/dio.dart';
import '../storage/secure_storage_service.dart';

typedef OnAuthFailureCallback = void Function();
typedef OnAccountSuspendedCallback = void Function();

class AuthInterceptor extends Interceptor {
  final SecureStorageService _storage;
  final Dio _refreshDio;
  final OnAuthFailureCallback? onAuthFailure;
  final OnAccountSuspendedCallback? onAccountSuspended;
  Future<String?>? _refreshFuture;

  AuthInterceptor({
    required SecureStorageService storage,
    required Dio refreshDio,
    this.onAuthFailure,
    this.onAccountSuspended,
  })  : _storage = storage,
        _refreshDio = refreshDio;

  /// Coalesces concurrent 401 refresh attempts into a single HTTP request so
  /// single-use refresh tokens are never invalidated by parallel calls.
  Future<String?> _performSingleFlightRefresh() {
    final existing = _refreshFuture;
    if (existing != null) return existing;

    final future = () async {
      try {
        final refreshToken = await _storage.getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) {
          await _storage.clearAll();
          onAuthFailure?.call();
          return null;
        }

        final refreshResponse = await _refreshDio.post(
          '/auth/refresh',
          data: {'refreshToken': refreshToken},
        );

        if (refreshResponse.statusCode == 200 &&
            refreshResponse.data is Map<String, dynamic>) {
          final data = refreshResponse.data['data'] as Map<String, dynamic>?;
          final newAccessToken = data?['accessToken'] as String?;
          final newRefreshToken =
              data?['refreshToken'] as String? ?? refreshToken;

          if (newAccessToken != null && newAccessToken.isNotEmpty) {
            await _storage.saveTokens(
              accessToken: newAccessToken,
              refreshToken: newRefreshToken,
            );
            return newAccessToken;
          }
        }
        await _storage.clearAll();
        onAuthFailure?.call();
        return null;
      } catch (_) {
        await _storage.clearAll();
        onAuthFailure?.call();
        return null;
      } finally {
        _refreshFuture = null;
      }
    }();

    _refreshFuture = future;
    return future;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Attach access token if present and not already attached
    if (!options.headers.containsKey('Authorization')) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final responseData = err.response?.data;
    String? errorCode;
    if (responseData is Map<String, dynamic>) {
      final errorMap = responseData['error'];
      if (errorMap is Map<String, dynamic>) {
        errorCode = errorMap['code'] as String?;
      }
    }

    // Check for suspended account
    if (errorCode == 'ACCOUNT_SUSPENDED') {
      onAccountSuspended?.call();
      return handler.next(err);
    }

    // Check if 401 or ACCESS_TOKEN_EXPIRED
    final isUnauthorized = err.response?.statusCode == 401 ||
        errorCode == 'ACCESS_TOKEN_EXPIRED' ||
        errorCode == 'UNAUTHENTICATED' ||
        errorCode == 'INVALID_TOKEN';

    final isRefreshRoute = err.requestOptions.path.contains('/auth/refresh');
    final isLoginRoute = err.requestOptions.path.contains('/auth/login');

    if (isUnauthorized && !isRefreshRoute && !isLoginRoute) {
      final newAccessToken = await _performSingleFlightRefresh();
      if (newAccessToken != null) {
        try {
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $newAccessToken';
          final retryResponse = await _refreshDio.fetch(options);
          return handler.resolve(retryResponse);
        } on DioException catch (retryErr) {
          return handler.next(retryErr);
        }
      }
    }

    return handler.next(err);
  }
}

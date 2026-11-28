import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';

final authEventNotifierProvider = Provider<AuthEventNotifier>((ref) {
  return AuthEventNotifier();
});

class AuthEventNotifier extends ChangeNotifier {
  bool _isSuspended = false;
  bool _isUnauthenticated = false;

  bool get isSuspended => _isSuspended;
  bool get isUnauthenticated => _isUnauthenticated;

  void triggerSuspended() {
    _isSuspended = true;
    notifyListeners();
  }

  void triggerUnauthenticated() {
    _isUnauthenticated = true;
    notifyListeners();
  }

  void reset() {
    _isSuspended = false;
    _isUnauthenticated = false;
    notifyListeners();
  }
}

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageServiceProvider);
  final authNotifier = ref.watch(authEventNotifierProvider);
  final serverHost = ref.watch(serverUrlProvider);

  final baseOptions = BaseOptions(
    baseUrl: '$serverHost/api/v1',
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    sendTimeout: AppConfig.sendTimeout,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(baseOptions);

  // Dedicated un-intercepted Dio instance for refresh calls to prevent recursion
  final refreshDio = Dio(baseOptions);

  dio.interceptors.add(
    AuthInterceptor(
      storage: storage,
      refreshDio: refreshDio,
      onAccountSuspended: () => authNotifier.triggerSuspended(),
      onAuthFailure: () => authNotifier.triggerUnauthenticated(),
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: false,
        responseBody: false,
        responseHeader: false,
        error: true,
      ),
    );
  }

  return dio;
});

class ApiClient {
  final Dio _dio;

  ApiClient(this._dio);

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw AppException.fromDioError(e);
    }
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});

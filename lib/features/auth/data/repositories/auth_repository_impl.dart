import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../api/auth_api.dart';
import '../dto/auth_response_dto.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

final authApiProvider = Provider<AuthApi>((ref) {
  return AuthApi(ref.watch(apiClientProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    api: ref.watch(authApiProvider),
    storage: ref.watch(secureStorageServiceProvider),
  );
});

class AuthRepositoryImpl implements AuthRepository {
  final AuthApi _api;
  final SecureStorageService _storage;

  AuthRepositoryImpl({
    required AuthApi api,
    required SecureStorageService storage,
  })  : _api = api,
        _storage = storage;

  @override
  Future<UserEntity> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return _api.register(
      username: username,
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );
  }

  @override
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _api.login(email: email, password: password);

    if (response.accessToken != null) {
      await _storage.saveTokens(
        accessToken: response.accessToken!,
        refreshToken: response.refreshToken ?? '',
      );
    }

    await _storage.saveUserData(
      userId: response.user.id,
      role: response.user.globalRole,
      status: response.user.status,
    );

    return response;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final token = await _storage.getAccessToken();
      if (token == null || token.isEmpty) return null;
      return await _api.getMe();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      await _api.logout(refreshToken);
    } catch (_) {
      // Continue clearing local storage even if network request fails
    } finally {
      await _storage.clearAll();
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  @override
  Future<String?> getUserStatus() async {
    return _storage.getUserStatus();
  }
}

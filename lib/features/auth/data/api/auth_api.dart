import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../dto/auth_response_dto.dart';
import '../../domain/entities/user_entity.dart';

class AuthApi {
  final ApiClient _client;

  AuthApi(this._client);

  String? _extractRefreshTokenFromCookies(Headers headers) {
    final setCookies = headers['set-cookie'];
    if (setCookies == null || setCookies.isEmpty) return null;

    for (final cookie in setCookies) {
      final parts = cookie.split(';');
      for (final part in parts) {
        final pair = part.trim().split('=');
        if (pair.length == 2) {
          final key = pair[0].trim().toLowerCase();
          if (key == 'sawty_refresh' || key == 'refreshtoken' || key.contains('refresh')) {
            return Uri.decodeComponent(pair[1].trim());
          }
        }
      }
    }
    return null;
  }

  Future<UserEntity> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.register,
      data: {
        'username': username.trim(),
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final userMap = data['user'] as Map<String, dynamic>;
    return UserEntity.fromJson(userMap);
  }

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(
      ApiEndpoints.login,
      data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      },
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final refreshTokenFromHeader = _extractRefreshTokenFromCookies(response.headers);

    return AuthResponseDto.fromJson(
      data,
      refreshTokenFromHeader: refreshTokenFromHeader,
    );
  }

  Future<UserEntity> getMe() async {
    final response = await _client.get(ApiEndpoints.me);
    final data = response.data['data'] as Map<String, dynamic>;
    final userMap = data['user'] as Map<String, dynamic>;
    return UserEntity.fromJson(userMap);
  }

  Future<void> logout(String? refreshToken) async {
    await _client.post(
      ApiEndpoints.logout,
      data: refreshToken != null ? {'refreshToken': refreshToken} : null,
    );
  }
}

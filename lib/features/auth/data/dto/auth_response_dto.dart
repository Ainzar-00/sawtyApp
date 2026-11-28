import '../../domain/entities/user_entity.dart';

class AuthResponseDto {
  final String? accessToken;
  final String? refreshToken;
  final UserEntity user;

  const AuthResponseDto({
    this.accessToken,
    this.refreshToken,
    required this.user,
  });

  factory AuthResponseDto.fromJson(
    Map<String, dynamic> json, {
    String? refreshTokenFromHeader,
  }) {
    final userMap = json['user'] as Map<String, dynamic>? ?? json;
    return AuthResponseDto(
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String? ?? refreshTokenFromHeader,
      user: UserEntity.fromJson(userMap),
    );
  }
}

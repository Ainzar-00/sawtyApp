import '../entities/user_entity.dart';
import '../../data/dto/auth_response_dto.dart';

abstract class AuthRepository {
  Future<UserEntity> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthResponseDto> login({
    required String email,
    required String password,
  });

  Future<UserEntity?> getCurrentUser();

  Future<void> logout();

  Future<bool> isAuthenticated();

  Future<String?> getUserStatus();
}

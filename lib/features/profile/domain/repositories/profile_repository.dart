import '../../../auth/domain/entities/user_entity.dart';

abstract class ProfileRepository {
  Future<UserEntity> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    String? bio,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> updateSettings({
    String? language,
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../api/profile_api.dart';
import '../../domain/repositories/profile_repository.dart';

final profileApiProvider = Provider<ProfileApi>((ref) {
  return ProfileApi(ref.watch(apiClientProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileApiProvider));
});

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileApi _api;

  ProfileRepositoryImpl(this._api);

  @override
  Future<UserEntity> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    String? bio,
  }) {
    return _api.updateProfile(
      username: username,
      firstName: firstName,
      lastName: lastName,
      bio: bio,
    );
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _api.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> updateSettings({
    String? language,
  }) {
    return _api.updateSettings(language: language);
  }
}

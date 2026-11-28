import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/user_entity.dart';

class ProfileApi {
  final ApiClient _client;

  ProfileApi(this._client);

  Future<UserEntity> updateProfile({
    String? username,
    String? firstName,
    String? lastName,
    String? bio,
  }) async {
    final payload = <String, dynamic>{};
    if (username != null && username.isNotEmpty) payload['username'] = username;
    if (firstName != null && firstName.isNotEmpty) payload['firstName'] = firstName;
    if (lastName != null && lastName.isNotEmpty) payload['lastName'] = lastName;
    if (bio != null) payload['bio'] = bio;

    final response = await _client.patch(ApiEndpoints.userUpdateProfile, data: payload);
    final data = response.data['data'] as Map<String, dynamic>;
    final userMap = data['user'] as Map<String, dynamic>;
    return UserEntity.fromJson(userMap);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _client.patch(
      ApiEndpoints.userChangePassword,
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  Future<void> updateSettings({
    String? language,
  }) async {
    final payload = <String, dynamic>{};
    if (language != null) payload['language'] = language;
    await _client.patch(ApiEndpoints.userSettings, data: payload);
  }
}

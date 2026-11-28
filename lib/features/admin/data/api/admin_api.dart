import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/domain/entities/user_entity.dart';

final adminApiProvider = Provider<AdminApi>((ref) {
  return AdminApi(ref.watch(apiClientProvider));
});

class AdminApi {
  final ApiClient _client;

  AdminApi(this._client);

  Future<List<UserEntity>> listUsers({String? status, int limit = 50}) async {
    final response = await _client.get(
      ApiEndpoints.adminUsers,
      queryParameters: {
        'limit': limit,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    final rawUsers = data['users'] as List<dynamic>? ?? const [];
    return rawUsers
        .whereType<Map<String, dynamic>>()
        .map(UserEntity.fromJson)
        .toList();
  }

  Future<UserEntity> setUserStatus({
    required String userId,
    required String status,
  }) async {
    final response = await _client.patch(
      ApiEndpoints.adminUserStatus(userId),
      data: {'status': status},
    );
    final data = response.data['data'] as Map<String, dynamic>? ?? {};
    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    return UserEntity.fromJson(userMap);
  }
}

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/group_entity.dart';

class GroupsApi {
  final ApiClient _client;

  GroupsApi(this._client);

  Future<List<GroupEntity>> getGroups({int page = 1, int limit = 20}) async {
    final response = await _client.get(
      ApiEndpoints.groups,
      queryParameters: {'page': page, 'limit': limit},
    );
    final data = response.data['data'] as Map<String, dynamic>;
    final list = data['groups'] as List<dynamic>? ?? [];
    return list.map((g) => GroupEntity.fromJson(g as Map<String, dynamic>)).toList();
  }

  Future<List<GroupEntity>> getMyGroups() async {
    final response = await _client.get(ApiEndpoints.myGroups);
    final data = response.data['data'] as Map<String, dynamic>;
    final memberships = data['memberships'] as List<dynamic>? ?? [];
    return memberships.map((g) {
      if (g is Map<String, dynamic>) {
        if (g.containsKey('group') && g['group'] is Map<String, dynamic>) {
          final groupMap = Map<String, dynamic>.from(g['group'] as Map<String, dynamic>);
          groupMap['myMembership'] = {'status': g['status'], 'role': g['role']};
          return GroupEntity.fromJson(groupMap);
        }
        return GroupEntity.fromJson(g);
      }
      return const GroupEntity(id: '', name: '', slug: '');
    }).toList();
  }

  Future<GroupEntity> getGroupById(String id) async {
    final response = await _client.get(ApiEndpoints.groupById(id));
    final data = response.data['data'] as Map<String, dynamic>;
    final groupMap = data['group'] as Map<String, dynamic>;
    return GroupEntity.fromJson(groupMap);
  }

  Future<void> joinGroup(String id) async {
    await _client.post(ApiEndpoints.groupJoin(id));
  }

  Future<void> leaveGroup(String id) async {
    await _client.post(ApiEndpoints.groupLeave(id));
  }
}

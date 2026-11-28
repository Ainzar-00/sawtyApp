import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/repositories/groups_repository.dart';
import '../api/groups_api.dart';

final groupsApiProvider = Provider<GroupsApi>((ref) {
  return GroupsApi(ref.watch(apiClientProvider));
});

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  return GroupsRepositoryImpl(ref.watch(groupsApiProvider));
});

class GroupsRepositoryImpl implements GroupsRepository {
  final GroupsApi _api;

  GroupsRepositoryImpl(this._api);

  @override
  Future<List<GroupEntity>> getGroups({int page = 1, int limit = 20}) {
    return _api.getGroups(page: page, limit: limit);
  }

  @override
  Future<List<GroupEntity>> getMyGroups() {
    return _api.getMyGroups();
  }

  @override
  Future<GroupEntity> getGroupById(String id) {
    return _api.getGroupById(id);
  }

  @override
  Future<void> joinGroup(String id) {
    return _api.joinGroup(id);
  }

  @override
  Future<void> leaveGroup(String id) {
    return _api.leaveGroup(id);
  }
}

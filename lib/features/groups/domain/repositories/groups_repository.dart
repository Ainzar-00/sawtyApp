import '../../domain/entities/group_entity.dart';

abstract class GroupsRepository {
  Future<List<GroupEntity>> getGroups({int page = 1, int limit = 20});
  Future<List<GroupEntity>> getMyGroups();
  Future<GroupEntity> getGroupById(String id);
  Future<void> joinGroup(String id);
  Future<void> leaveGroup(String id);
}

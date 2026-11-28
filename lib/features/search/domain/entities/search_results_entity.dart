import '../../../groups/domain/entities/group_entity.dart';
import '../../../petitions/domain/entities/petition_entity.dart';
import '../../../polls/data/dto/poll_dto.dart';
import '../../../polls/domain/entities/poll_entity.dart';

class SearchResultsEntity {
  final List<PollEntity> polls;
  final List<PetitionEntity> petitions;
  final List<GroupEntity> groups;

  const SearchResultsEntity({
    this.polls = const [],
    this.petitions = const [],
    this.groups = const [],
  });

  bool get isEmpty => polls.isEmpty && petitions.isEmpty && groups.isEmpty;

  int get totalCount => polls.length + petitions.length + groups.length;

  factory SearchResultsEntity.fromJson(Map<String, dynamic> json) {
    final rawPolls = json['polls'] as List<dynamic>? ?? const [];
    final rawPetitions = json['petitions'] as List<dynamic>? ?? const [];
    final rawGroups = json['groups'] as List<dynamic>? ?? const [];

    return SearchResultsEntity(
      polls: rawPolls
          .whereType<Map<String, dynamic>>()
          .map((e) => PollDto.fromJson(e).toEntity())
          .toList(),
      petitions: rawPetitions
          .whereType<Map<String, dynamic>>()
          .map(PetitionEntity.fromJson)
          .toList(),
      groups: rawGroups
          .whereType<Map<String, dynamic>>()
          .map(GroupEntity.fromJson)
          .toList(),
    );
  }
}

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../dto/poll_dto.dart';
import '../../domain/entities/poll_entity.dart';
import '../../domain/entities/poll_results_entity.dart';
import '../../domain/entities/vote_entity.dart';
import '../../domain/entities/poll_participant_entity.dart';

class PollsApi {
  final ApiClient _client;

  PollsApi(this._client);

  Future<PollListResponseDto> getPublishedPolls({
    int page = 1,
    int limit = 20,
    String? visibility,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (visibility != null && visibility.isNotEmpty && visibility != 'all') {
      queryParams['visibility'] = visibility;
    }

    final response = await _client.get(
      ApiEndpoints.polls,
      queryParameters: queryParams,
    );

    final data = response.data['data'] as Map<String, dynamic>;
    return PollListResponseDto.fromJson(data);
  }

  Future<PollListResponseDto> getMyPolls({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await _client.get(
      ApiEndpoints.myPolls,
      queryParameters: queryParams,
    );

    final data = response.data['data'] as Map<String, dynamic>;
    return PollListResponseDto.fromJson(data);
  }

  Future<PollEntity> getPollById(String id) async {
    final response = await _client.get(ApiEndpoints.pollById(id));
    final data = response.data['data'] as Map<String, dynamic>;
    final pollMap = data['poll'] as Map<String, dynamic>;
    return PollDto.fromJson(pollMap).toEntity();
  }

  Future<VoteEntity> castVote({
    required String pollId,
    required String optionId,
  }) async {
    final response = await _client.post(
      ApiEndpoints.pollVote(pollId),
      data: {'optionId': optionId},
    );

    final data = response.data['data'] as Map<String, dynamic>;
    final voteMap = data['vote'] as Map<String, dynamic>;
    return VoteEntity.fromJson(voteMap);
  }

  Future<bool> hasUserVoted(String pollId) async {
    try {
      final response = await _client.get(ApiEndpoints.pollMyVote(pollId));
      final data = response.data['data'] as Map<String, dynamic>?;
      return data?['voted'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<PollResultsEntity> getPollResults(String pollId) async {
    final response = await _client.get(ApiEndpoints.pollResults(pollId));
    final data = response.data['data'] as Map<String, dynamic>;
    return PollResultsEntity.fromJson(data);
  }

  Future<List<PollParticipantEntity>> getPollParticipants(String pollId) async {
    final response = await _client.get(ApiEndpoints.pollParticipants(pollId));
    final data = response.data['data'] as Map<String, dynamic>;
    final rawParticipants = data['participants'] as List<dynamic>? ?? [];
    return rawParticipants
        .map((p) => PollParticipantEntity.fromJson(p as Map<String, dynamic>))
        .toList();
  }

  Future<PollEntity> createPoll(Map<String, dynamic> payload) async {
    final response = await _client.post(ApiEndpoints.polls, data: payload);
    final data = response.data['data'] as Map<String, dynamic>;
    final pollMap = data['poll'] as Map<String, dynamic>;
    return PollDto.fromJson(pollMap).toEntity();
  }

  Future<PollEntity> updatePoll(String pollId, Map<String, dynamic> payload) async {
    final response = await _client.patch(ApiEndpoints.pollById(pollId), data: payload);
    final data = response.data['data'] as Map<String, dynamic>;
    final pollMap = data['poll'] as Map<String, dynamic>;
    return PollDto.fromJson(pollMap).toEntity();
  }

  Future<PollEntity> publishPoll(String pollId) async {
    final response = await _client.post(ApiEndpoints.pollPublish(pollId));
    final data = response.data['data'] as Map<String, dynamic>;
    final pollMap = data['poll'] as Map<String, dynamic>;
    return PollDto.fromJson(pollMap).toEntity();
  }

  Future<PollEntity> closePoll(String pollId) async {
    final response = await _client.post(ApiEndpoints.pollClose(pollId));
    final data = response.data['data'] as Map<String, dynamic>;
    final pollMap = data['poll'] as Map<String, dynamic>;
    return PollDto.fromJson(pollMap).toEntity();
  }

  Future<void> deletePoll(String pollId) async {
    await _client.delete(ApiEndpoints.pollById(pollId));
  }
}

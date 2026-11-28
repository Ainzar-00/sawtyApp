import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../api/polls_api.dart';
import '../dto/poll_dto.dart';
import '../../domain/entities/poll_entity.dart';
import '../../domain/entities/poll_results_entity.dart';
import '../../domain/entities/vote_entity.dart';
import '../../domain/entities/poll_participant_entity.dart';
import '../../domain/repositories/polls_repository.dart';

final pollsApiProvider = Provider<PollsApi>((ref) {
  return PollsApi(ref.watch(apiClientProvider));
});

final pollsRepositoryProvider = Provider<PollsRepository>((ref) {
  return PollsRepositoryImpl(ref.watch(pollsApiProvider));
});

class PollsRepositoryImpl implements PollsRepository {
  final PollsApi _api;

  PollsRepositoryImpl(this._api);

  @override
  Future<PollListResponseDto> getPublishedPolls({
    int page = 1,
    int limit = 20,
    String? visibility,
  }) async {
    return _api.getPublishedPolls(
      page: page,
      limit: limit,
      visibility: visibility,
    );
  }

  @override
  Future<PollListResponseDto> getMyPolls({
    int page = 1,
    int limit = 20,
    String? status,
  }) async {
    return _api.getMyPolls(
      page: page,
      limit: limit,
      status: status,
    );
  }

  @override
  Future<PollEntity> getPollById(String id) async {
    return _api.getPollById(id);
  }

  @override
  Future<VoteEntity> castVote({
    required String pollId,
    required String optionId,
  }) async {
    return _api.castVote(
      pollId: pollId,
      optionId: optionId,
    );
  }

  @override
  Future<bool> hasUserVoted(String pollId) async {
    return _api.hasUserVoted(pollId);
  }

  @override
  Future<PollResultsEntity> getPollResults(String pollId) async {
    return _api.getPollResults(pollId);
  }

  @override
  Future<List<PollParticipantEntity>> getPollParticipants(String pollId) async {
    return _api.getPollParticipants(pollId);
  }

  @override
  Future<PollEntity> createPoll(Map<String, dynamic> payload) async {
    return _api.createPoll(payload);
  }

  @override
  Future<PollEntity> updatePoll(String pollId, Map<String, dynamic> payload) async {
    return _api.updatePoll(pollId, payload);
  }

  @override
  Future<PollEntity> publishPoll(String pollId) async {
    return _api.publishPoll(pollId);
  }

  @override
  Future<PollEntity> closePoll(String pollId) async {
    return _api.closePoll(pollId);
  }

  @override
  Future<void> deletePoll(String pollId) async {
    return _api.deletePoll(pollId);
  }
}

import '../entities/poll_entity.dart';
import '../entities/poll_results_entity.dart';
import '../entities/vote_entity.dart';
import '../entities/poll_participant_entity.dart';
import '../../data/dto/poll_dto.dart';

abstract class PollsRepository {
  Future<PollListResponseDto> getPublishedPolls({
    int page = 1,
    int limit = 20,
    String? visibility,
  });

  Future<PollListResponseDto> getMyPolls({
    int page = 1,
    int limit = 20,
    String? status,
  });

  Future<PollEntity> getPollById(String id);

  Future<VoteEntity> castVote({
    required String pollId,
    required String optionId,
  });

  Future<bool> hasUserVoted(String pollId);

  Future<PollResultsEntity> getPollResults(String pollId);

  Future<List<PollParticipantEntity>> getPollParticipants(String pollId);

  Future<PollEntity> createPoll(Map<String, dynamic> payload);

  Future<PollEntity> updatePoll(String pollId, Map<String, dynamic> payload);

  Future<PollEntity> publishPoll(String pollId);

  Future<PollEntity> closePoll(String pollId);

  Future<void> deletePoll(String pollId);
}

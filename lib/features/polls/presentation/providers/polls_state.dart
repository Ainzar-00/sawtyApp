import '../../domain/entities/poll_entity.dart';
import '../../domain/entities/poll_results_entity.dart';
import '../../domain/entities/poll_participant_entity.dart';

class PollsListState {
  final List<PollEntity> polls;
  final bool isLoading;
  final bool isRefreshing;
  final String? errorMessage;
  final String? errorCode;
  final int page;
  final bool hasMore;
  final String selectedFilter; // 'all' | 'public' | 'groups'

  const PollsListState({
    this.polls = const [],
    this.isLoading = false,
    this.isRefreshing = false,
    this.errorMessage,
    this.errorCode,
    this.page = 1,
    this.hasMore = true,
    this.selectedFilter = 'all',
  });

  PollsListState copyWith({
    List<PollEntity>? polls,
    bool? isLoading,
    bool? isRefreshing,
    String? errorMessage,
    String? errorCode,
    int? page,
    bool? hasMore,
    String? selectedFilter,
  }) {
    return PollsListState(
      polls: polls ?? this.polls,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      errorMessage: errorMessage,
      errorCode: errorCode,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      selectedFilter: selectedFilter ?? this.selectedFilter,
    );
  }
}

class PollDetailState {
  final PollEntity? poll;
  final bool isLoading;
  final bool isVoting;
  final bool hasVoted;
  final String? selectedOptionId;
  final PollResultsEntity? results;
  final bool resultsLoading;
  final String? resultsError;
  final List<PollParticipantEntity> participants;
  final bool participantsLoading;
  final bool participantsHidden;
  final String? errorMessage;
  final String? errorCode;
  final bool voteSuccess;

  const PollDetailState({
    this.poll,
    this.isLoading = false,
    this.isVoting = false,
    this.hasVoted = false,
    this.selectedOptionId,
    this.results,
    this.resultsLoading = false,
    this.resultsError,
    this.participants = const [],
    this.participantsLoading = false,
    this.participantsHidden = false,
    this.errorMessage,
    this.errorCode,
    this.voteSuccess = false,
  });

  bool get canVote =>
      poll != null &&
      poll!.isOpenForVoting &&
      !hasVoted &&
      !isVoting &&
      selectedOptionId != null;

  bool get shouldShowResults =>
      results != null ||
      (poll != null && (hasVoted || poll!.isClosed));

  PollDetailState copyWith({
    PollEntity? poll,
    bool? isLoading,
    bool? isVoting,
    bool? hasVoted,
    String? selectedOptionId,
    PollResultsEntity? results,
    bool? resultsLoading,
    String? resultsError,
    List<PollParticipantEntity>? participants,
    bool? participantsLoading,
    bool? participantsHidden,
    String? errorMessage,
    String? errorCode,
    bool? voteSuccess,
  }) {
    return PollDetailState(
      poll: poll ?? this.poll,
      isLoading: isLoading ?? this.isLoading,
      isVoting: isVoting ?? this.isVoting,
      hasVoted: hasVoted ?? this.hasVoted,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      results: results ?? this.results,
      resultsLoading: resultsLoading ?? this.resultsLoading,
      resultsError: resultsError,
      participants: participants ?? this.participants,
      participantsLoading: participantsLoading ?? this.participantsLoading,
      participantsHidden: participantsHidden ?? this.participantsHidden,
      errorMessage: errorMessage,
      errorCode: errorCode,
      voteSuccess: voteSuccess ?? this.voteSuccess,
    );
  }
}

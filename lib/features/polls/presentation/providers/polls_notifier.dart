import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/socket_service.dart';
import '../../domain/entities/poll_entity.dart';
import '../../domain/entities/poll_results_entity.dart';
import '../../domain/repositories/polls_repository.dart';
import '../../data/repositories/polls_repository_impl.dart';
import 'polls_state.dart';

final pollsListNotifierProvider =
    StateNotifierProvider<PollsListNotifier, PollsListState>((ref) {
  return PollsListNotifier(
    ref.watch(pollsRepositoryProvider),
    socketService: ref.watch(socketServiceProvider),
  );
});

class PollsListNotifier extends StateNotifier<PollsListState> {
  final PollsRepository _repository;
  final SocketService? _socketService;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  PollsListNotifier(
    this._repository, {
    SocketService? socketService,
  })  : _socketService = socketService,
        super(const PollsListState()) {
    fetchPolls();
    _initSocketListeners();
  }

  void _initSocketListeners() {
    final socket = _socketService;
    if (socket == null) return;

    _subscriptions.add(
      socket.onCatalogInvalidate.listen((event) {
        if (event.resourceType == 'poll' && mounted) {
          fetchPolls(refresh: true);
        }
      }),
    );

    _subscriptions.add(
      socket.onPollResultsUpdated.listen((results) {
        if (!mounted) return;
        final updatedList = state.polls.map((poll) {
          if (poll.id == results.pollId) {
            return poll.copyWith(totalVotes: results.totalVotes);
          }
          return poll;
        }).toList();
        state = state.copyWith(polls: updatedList);
      }),
    );

    _subscriptions.add(
      socket.onPollLifecycle.listen((event) {
        if (!mounted) return;
        if (event.status == 'closed') {
          final updatedList = state.polls.map((poll) {
            if (poll.id == event.pollId) {
              return poll.copyWith(
                status: 'closed',
                closedAt: event.closedAt,
              );
            }
            return poll;
          }).toList();
          state = state.copyWith(polls: updatedList);
        } else if (event.status == 'published') {
          fetchPolls(refresh: true);
        }
      }),
    );
  }

  Future<void> fetchPolls({bool refresh = false, bool force = false}) async {
    if (!force && (state.isLoading || state.isRefreshing)) return;
    if (!refresh && !force && !state.hasMore) return;

    if (refresh) {
      state = state.copyWith(
        isRefreshing: state.polls.isNotEmpty,
        isLoading: state.polls.isEmpty,
        errorMessage: null,
      );
    } else if (state.polls.isEmpty) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    final targetPage = refresh ? 1 : state.page;
    final filter = state.selectedFilter == 'all' ? null : state.selectedFilter;

    try {
      final response = await _repository.getPublishedPolls(
        page: targetPage,
        limit: 20,
        visibility: filter,
      );

      if (!mounted) return;

      final newPolls = refresh
          ? response.polls
          : [...state.polls, ...response.polls];

      state = state.copyWith(
        polls: newPolls,
        isLoading: false,
        isRefreshing: false,
        page: targetPage + 1,
        hasMore: response.polls.length >= 20,
        errorMessage: null,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: e.message,
        errorCode: e.code,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: 'Impossible de charger les sondages. Veuillez réessayer.',
      );
    }
  }

  Future<void> setFilter(String filter) async {
    if (state.selectedFilter == filter) return;
    state = state.copyWith(
      selectedFilter: filter,
      polls: [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isRefreshing: false,
    );
    await fetchPolls(refresh: true, force: true);
  }

  void updatePollLocally(PollEntity updatedPoll) {
    final updatedList = state.polls.map((p) {
      return p.id == updatedPoll.id ? updatedPoll : p;
    }).toList();
    state = state.copyWith(polls: updatedList);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    super.dispose();
  }
}

final pollDetailNotifierProvider = StateNotifierProvider.autoDispose
    .family<PollDetailNotifier, PollDetailState, String>((ref, pollId) {
  return PollDetailNotifier(
    ref.watch(pollsRepositoryProvider),
    pollId,
    socketService: ref.watch(socketServiceProvider),
  );
});

class PollDetailNotifier extends StateNotifier<PollDetailState> {
  final PollsRepository _repository;
  final String pollId;
  final SocketService? _socketService;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  PollDetailNotifier(
    this._repository,
    this.pollId, {
    SocketService? socketService,
  })  : _socketService = socketService,
        super(const PollDetailState()) {
    loadPollDetail();
    _initSocketRoom();
  }

  void _initSocketRoom() {
    final socket = _socketService;
    if (socket == null) return;

    socket.joinPoll(pollId);

    _subscriptions.add(
      socket.onPollResultsUpdated.listen((results) {
        if (!mounted || results.pollId != pollId) return;
        updateResultsFromSocket(results);
      }),
    );

    _subscriptions.add(
      socket.onPollLifecycle.listen((event) {
        if (!mounted || event.pollId != pollId) return;
        updateStatusFromSocket(event.status, closedAt: event.closedAt);
        if (event.status == 'closed' && state.results == null) {
          loadResults();
        }
      }),
    );
  }

  Future<void> loadPollDetail({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: state.poll == null, errorMessage: null);
    try {
      final results = await Future.wait([
        _repository.getPollById(pollId),
        _repository.hasUserVoted(pollId),
      ]);
      final poll = results[0] as PollEntity;
      final hasVoted = results[1] as bool;

      if (!mounted) return;

      state = state.copyWith(
        poll: poll,
        hasVoted: hasVoted,
        isLoading: false,
      );

      // Concurrently load results and participants if eligible
      final futures = <Future<dynamic>>[];
      if (hasVoted || poll.isClosed) {
        futures.add(loadResults());
      }
      if (!poll.isVoterVisibilityHidden) {
        futures.add(loadParticipants());
      }
      if (futures.isNotEmpty) {
        await Future.wait(futures);
      }
    } on AppException catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
        errorCode: e.code,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Impossible de charger ce sondage.',
      );
    }
  }

  void selectOption(String optionId) {
    if (state.hasVoted || (state.poll != null && !state.poll!.isOpenForVoting)) {
      return;
    }
    state = state.copyWith(selectedOptionId: optionId);
  }

  Future<bool> castVote() async {
    final optionId = state.selectedOptionId;
    if (optionId == null || state.isVoting || state.hasVoted) return false;

    state = state.copyWith(isVoting: true, errorMessage: null, voteSuccess: false);

    try {
      await _repository.castVote(
        pollId: pollId,
        optionId: optionId,
      );

      if (!mounted) return true;

      final updatedPoll = state.poll?.copyWith(
        totalVotes: (state.poll?.totalVotes ?? 0) + 1,
      );

      state = state.copyWith(
        isVoting: false,
        hasVoted: true,
        voteSuccess: true,
        poll: updatedPoll,
      );

      // Load results after voting
      await loadResults();

      return true;
    } on AppException catch (e) {
      if (!mounted) return false;
      if (e.isDuplicateVote) {
        state = state.copyWith(
          isVoting: false,
          hasVoted: true,
          errorMessage: 'Vous avez déjà voté pour ce sondage.',
          errorCode: e.code,
        );
        await loadResults();
      } else {
        state = state.copyWith(
          isVoting: false,
          errorMessage: e.message,
          errorCode: e.code,
        );
      }
      return false;
    } catch (_) {
      if (!mounted) return false;
      state = state.copyWith(
        isVoting: false,
        errorMessage: 'Une erreur est survenue lors du vote.',
      );
      return false;
    }
  }

  Future<void> loadResults() async {
    state = state.copyWith(resultsLoading: true, resultsError: null);
    try {
      final results = await _repository.getPollResults(pollId);
      if (!mounted) return;
      state = state.copyWith(
        results: results,
        resultsLoading: false,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        resultsLoading: false,
        resultsError: e.isResultsHidden
            ? 'Les résultats seront disponibles à la clôture du sondage.'
            : e.message,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        resultsLoading: false,
        resultsError: 'Impossible de charger les résultats.',
      );
    }
  }

  Future<void> loadParticipants() async {
    state = state.copyWith(participantsLoading: true);
    try {
      final participants = await _repository.getPollParticipants(pollId);
      if (!mounted) return;
      state = state.copyWith(
        participants: participants,
        participantsLoading: false,
        participantsHidden: false,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        participantsLoading: false,
        participantsHidden: e.isParticipantsHidden,
      );
    } catch (_) {
      if (!mounted) return;
      state = state.copyWith(
        participantsLoading: false,
      );
    }
  }

  void updateResultsFromSocket(PollResultsEntity newResults) {
    state = state.copyWith(
      results: newResults,
      poll: state.poll?.copyWith(totalVotes: newResults.totalVotes),
    );
  }

  void updateStatusFromSocket(String status, {DateTime? closedAt}) {
    state = state.copyWith(
      poll: state.poll?.copyWith(
        status: status,
        closedAt: closedAt ?? state.poll?.closedAt,
      ),
    );
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _socketService?.leavePoll(pollId);
    super.dispose();
  }
}

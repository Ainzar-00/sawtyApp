import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/socket_service.dart';
import '../../domain/entities/petition_entity.dart';
import '../../domain/repositories/petitions_repository.dart';
import '../../data/repositories/petitions_repository_impl.dart';
import 'petitions_state.dart';

final petitionsListNotifierProvider =
    StateNotifierProvider<PetitionsListNotifier, PetitionsListState>((ref) {
  return PetitionsListNotifier(
    ref.watch(petitionsRepositoryProvider),
    socketService: ref.watch(socketServiceProvider),
  );
});

class PetitionsListNotifier extends StateNotifier<PetitionsListState> {
  final PetitionsRepository _repository;
  final SocketService? _socketService;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  PetitionsListNotifier(
    this._repository, {
    SocketService? socketService,
  })  : _socketService = socketService,
        super(const PetitionsListState()) {
    fetchPetitions();
    _initSocketListeners();
  }

  void _initSocketListeners() {
    final socket = _socketService;
    if (socket == null) return;

    _subscriptions.add(
      socket.onCatalogInvalidate.listen((event) {
        if (event.resourceType == 'petition' && mounted) {
          fetchPetitions(refresh: true);
        }
      }),
    );

    _subscriptions.add(
      socket.onPetitionSignatureUpdated.listen((event) {
        if (!mounted) return;
        updatePetitionLocally(
          event.petitionId,
          totalSignatures: event.totalSignatures,
          targetSignatures: event.targetSignatures,
        );
      }),
    );

    _subscriptions.add(
      socket.onPetitionLifecycle.listen((event) {
        if (!mounted) return;
        final exists = state.petitions.any((p) => p.id == event.petitionId);
        if (exists) {
          updatePetitionLocally(
            event.petitionId,
            status: event.status,
            closedAt: event.closedAt,
          );
        } else if (event.status == 'published') {
          fetchPetitions(refresh: true);
        }
      }),
    );
  }

  Future<void> fetchPetitions({bool refresh = false, bool force = false}) async {
    if (!force && (state.isLoading || state.isRefreshing)) return;
    if (!refresh && !force && !state.hasMore) return;

    if (refresh) {
      state = state.copyWith(
        isRefreshing: state.petitions.isNotEmpty,
        isLoading: state.petitions.isEmpty,
        errorMessage: null,
      );
    } else if (state.petitions.isEmpty) {
      state = state.copyWith(isLoading: true, errorMessage: null);
    }

    final targetPage = refresh ? 1 : state.page;
    final filter = state.selectedFilter == 'all' ? null : state.selectedFilter;

    try {
      final response = await _repository.getPublishedPetitions(
        page: targetPage,
        limit: 20,
        visibility: filter,
      );

      if (!mounted) return;

      final newPetitions = refresh
          ? response.petitions
          : [...state.petitions, ...response.petitions];

      state = state.copyWith(
        petitions: newPetitions,
        isLoading: false,
        isRefreshing: false,
        page: targetPage + 1,
        hasMore: response.petitions.length >= 20,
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
        errorMessage: 'Impossible de charger les pétitions. Veuillez réessayer.',
      );
    }
  }

  Future<void> setFilter(String filter) async {
    if (state.selectedFilter == filter) return;
    state = state.copyWith(
      selectedFilter: filter,
      petitions: [],
      page: 1,
      hasMore: true,
      isLoading: true,
      isRefreshing: false,
    );
    await fetchPetitions(refresh: true, force: true);
  }

  void updatePetitionLocally(
    String petitionId, {
    int? totalSignatures,
    int? targetSignatures,
    String? status,
    DateTime? closedAt,
  }) {
    final updatedList = state.petitions.map((p) {
      if (p.id == petitionId) {
        return p.copyWith(
          totalSignatures: totalSignatures ?? p.totalSignatures,
          targetSignatures: targetSignatures ?? p.targetSignatures,
          status: status ?? p.status,
          closedAt: closedAt ?? p.closedAt,
        );
      }
      return p;
    }).toList();
    state = state.copyWith(petitions: updatedList);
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

final petitionDetailNotifierProvider = StateNotifierProvider.autoDispose
    .family<PetitionDetailNotifier, PetitionDetailState, String>((ref, petitionId) {
  return PetitionDetailNotifier(
    ref.watch(petitionsRepositoryProvider),
    petitionId,
    socketService: ref.watch(socketServiceProvider),
  );
});

class PetitionDetailNotifier extends StateNotifier<PetitionDetailState> {
  final PetitionsRepository _repository;
  final String petitionId;
  final SocketService? _socketService;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  PetitionDetailNotifier(
    this._repository,
    this.petitionId, {
    SocketService? socketService,
  })  : _socketService = socketService,
        super(const PetitionDetailState()) {
    loadPetitionDetail();
    _initSocketRoom();
  }

  void _initSocketRoom() {
    final socket = _socketService;
    if (socket == null) return;

    socket.joinPetition(petitionId);

    _subscriptions.add(
      socket.onPetitionSignatureUpdated.listen((event) {
        if (!mounted || event.petitionId != petitionId) return;
        updateProgressFromSocket(
          event.totalSignatures,
          targetSignatures: event.targetSignatures,
        );
      }),
    );

    _subscriptions.add(
      socket.onPetitionLifecycle.listen((event) {
        if (!mounted || event.petitionId != petitionId) return;
        updateStatusFromSocket(event.status, closedAt: event.closedAt);
      }),
    );
  }

  Future<void> loadPetitionDetail({bool forceRefresh = false}) async {
    state = state.copyWith(isLoading: state.petition == null, errorMessage: null);
    try {
      final results = await Future.wait([
        _repository.getPetitionById(petitionId),
        _repository.hasUserSigned(petitionId),
      ]);
      final petition = results[0] as PetitionEntity;
      final hasSigned = results[1] as bool;

      if (!mounted) return;

      state = state.copyWith(
        petition: petition,
        hasSigned: hasSigned,
        isLoading: false,
      );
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
        errorMessage: 'Impossible de charger cette pétition.',
      );
    }
  }

  Future<bool> sign() async {
    if (state.isSigning || state.hasSigned) return false;

    state = state.copyWith(isSigning: true, errorMessage: null, signSuccess: false);

    try {
      await _repository.signPetition(petitionId);

      if (!mounted) return true;

      final updatedPetition = state.petition?.copyWith(
        totalSignatures: (state.petition?.totalSignatures ?? 0) + 1,
      );

      state = state.copyWith(
        isSigning: false,
        hasSigned: true,
        signSuccess: true,
        petition: updatedPetition,
      );

      return true;
    } on AppException catch (e) {
      if (!mounted) return false;
      if (e.isDuplicateSignature) {
        state = state.copyWith(
          isSigning: false,
          hasSigned: true,
          errorMessage: null,
        );
      } else {
        state = state.copyWith(
          isSigning: false,
          errorMessage: e.message,
          errorCode: e.code,
        );
      }
      return false;
    } catch (_) {
      if (!mounted) return false;
      state = state.copyWith(
        isSigning: false,
        errorMessage: 'Une erreur est survenue lors de la signature.',
      );
      return false;
    }
  }

  void updateProgressFromSocket(int totalSignatures, {int? targetSignatures}) {
    state = state.copyWith(
      petition: state.petition?.copyWith(
        totalSignatures: totalSignatures,
        targetSignatures: targetSignatures ?? state.petition?.targetSignatures,
      ),
    );
  }

  void updateStatusFromSocket(String status, {DateTime? closedAt}) {
    state = state.copyWith(
      petition: state.petition?.copyWith(
        status: status,
        closedAt: closedAt ?? state.petition?.closedAt,
      ),
    );
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _subscriptions.clear();
    _socketService?.leavePetition(petitionId);
    super.dispose();
  }
}

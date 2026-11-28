import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sawty/core/network/socket_events.dart';
import 'package:sawty/core/network/socket_service.dart';
import 'package:sawty/features/petitions/data/dto/petition_dto.dart';
import 'package:sawty/features/petitions/domain/entities/petition_entity.dart';
import 'package:sawty/features/petitions/domain/repositories/petitions_repository.dart';
import 'package:sawty/features/petitions/presentation/providers/petitions_notifier.dart';
import 'package:sawty/features/polls/data/dto/poll_dto.dart';
import 'package:sawty/features/polls/domain/entities/poll_entity.dart';
import 'package:sawty/features/polls/domain/entities/poll_results_entity.dart';
import 'package:sawty/features/polls/domain/repositories/polls_repository.dart';
import 'package:sawty/features/polls/presentation/providers/polls_notifier.dart';

class MockPollsRepository extends Mock implements PollsRepository {}

class MockPetitionsRepository extends Mock implements PetitionsRepository {}

class FakeSocketService extends Mock implements SocketService {
  final pollResultsController = StreamController<PollResultsEntity>.broadcast();
  final pollLifecycleController = StreamController<PollLifecycleEvent>.broadcast();
  final petitionSignatureController =
      StreamController<PetitionSignatureEvent>.broadcast();
  final petitionLifecycleController =
      StreamController<PetitionLifecycleEvent>.broadcast();
  final catalogInvalidateController =
      StreamController<CatalogInvalidateEvent>.broadcast();

  final List<String> joinedPolls = [];
  final List<String> leftPolls = [];
  final List<String> joinedPetitions = [];
  final List<String> leftPetitions = [];

  @override
  Stream<PollResultsEntity> get onPollResultsUpdated =>
      pollResultsController.stream;

  @override
  Stream<PollLifecycleEvent> get onPollLifecycle =>
      pollLifecycleController.stream;

  @override
  Stream<PetitionSignatureEvent> get onPetitionSignatureUpdated =>
      petitionSignatureController.stream;

  @override
  Stream<PetitionLifecycleEvent> get onPetitionLifecycle =>
      petitionLifecycleController.stream;

  @override
  Stream<CatalogInvalidateEvent> get onCatalogInvalidate =>
      catalogInvalidateController.stream;

  @override
  void joinPoll(String pollId) => joinedPolls.add(pollId);

  @override
  void leavePoll(String pollId) => leftPolls.add(pollId);

  @override
  void joinPetition(String petitionId) => joinedPetitions.add(petitionId);

  @override
  void leavePetition(String petitionId) => leftPetitions.add(petitionId);

  Future<void> closeAll() async {
    await pollResultsController.close();
    await pollLifecycleController.close();
    await petitionSignatureController.close();
    await petitionLifecycleController.close();
    await catalogInvalidateController.close();
  }
}

void main() {
  group('Socket Event Parsers', () {
    test('PollLifecycleEvent parses published and closed payloads', () {
      final published = PollLifecycleEvent.fromPublishedJson({
        'pollId': 'poll_1',
        'status': 'published',
      });
      expect(published.pollId, 'poll_1');
      expect(published.status, 'published');
      expect(published.closedAt, isNull);

      final closed = PollLifecycleEvent.fromClosedJson({
        'pollId': 'poll_1',
        'closedAt': '2026-11-26T00:00:00.000Z',
      });
      expect(closed.pollId, 'poll_1');
      expect(closed.status, 'closed');
      expect(closed.closedAt, isNotNull);
    });

    test('PetitionSignatureEvent parses signature update payload', () {
      final event = PetitionSignatureEvent.fromJson({
        'petitionId': 'pet_1',
        'totalSignatures': 245,
        'targetSignatures': 500,
      });

      expect(event.petitionId, 'pet_1');
      expect(event.totalSignatures, 245);
      expect(event.targetSignatures, 500);
    });

    test('PetitionLifecycleEvent parses published and closed payloads', () {
      final published = PetitionLifecycleEvent.fromPublishedJson({
        'petitionId': 'pet_2',
        'status': 'published',
      });
      expect(published.petitionId, 'pet_2');
      expect(published.status, 'published');

      final closed = PetitionLifecycleEvent.fromClosedJson({
        'petitionId': 'pet_2',
        'closedAt': '2026-11-26T01:00:00.000Z',
      });
      expect(closed.petitionId, 'pet_2');
      expect(closed.status, 'closed');
      expect(closed.closedAt, isNotNull);
    });

    test('CatalogInvalidateEvent and SocketNotificationEvent parse correctly', () {
      final invalidate = CatalogInvalidateEvent.fromJson({'resourceType': 'poll'});
      expect(invalidate.resourceType, 'poll');

      final notif = SocketNotificationEvent.fromJson({
        '_id': 'n_1',
        'type': 'group_poll_published',
        'title': 'Nouveau vote',
        'message': 'Budget participatif',
        'relatedEntity': {'entityType': 'poll', 'entityId': 'poll_99'},
        'createdAt': '2026-11-26T00:15:00.000Z',
      });

      expect(notif.id, 'n_1');
      expect(notif.type, 'group_poll_published');
      expect(notif.title, 'Nouveau vote');
      expect(notif.entityType, 'poll');
      expect(notif.entityId, 'poll_99');
    });

    test('SocketService.extractErrorCode extracts backend auth error codes', () {
      expect(
        SocketService.extractErrorCode({
          'data': {'code': 'ACCESS_TOKEN_EXPIRED'},
        }),
        'ACCESS_TOKEN_EXPIRED',
      );
      expect(
        SocketService.extractErrorCode({'code': 'ACCOUNT_ACCESS_REVOKED'}),
        'ACCOUNT_ACCESS_REVOKED',
      );
      expect(SocketService.extractErrorCode('random error'), isNull);
    });
  });

  group('Realtime Notifier Integration', () {
    late MockPollsRepository pollsRepo;
    late MockPetitionsRepository petitionsRepo;
    late FakeSocketService fakeSocket;

    setUp(() {
      pollsRepo = MockPollsRepository();
      petitionsRepo = MockPetitionsRepository();
      fakeSocket = FakeSocketService();
    });

    tearDown(() async {
      await fakeSocket.closeAll();
    });

    test('PollDetailNotifier joins room on init, reacts to socket updates, and leaves on dispose',
        () async {
      final poll = PollEntity(
        id: 'poll_rt_1',
        title: 'Sondage temps réel',
        createdBy: 'u1',
        options: const [
          PollOptionEntity(id: 'o1', text: 'Oui'),
          PollOptionEntity(id: 'o2', text: 'Non'),
        ],
        status: 'published',
        resultVisibility: 'immediate',
        endAt: DateTime.now().add(const Duration(days: 2)),
        totalVotes: 10,
      );

      when(() => pollsRepo.getPollById('poll_rt_1'))
          .thenAnswer((_) async => poll);
      when(() => pollsRepo.hasUserVoted('poll_rt_1'))
          .thenAnswer((_) async => true);
      when(() => pollsRepo.getPollResults('poll_rt_1')).thenAnswer(
        (_) async => const PollResultsEntity(
          pollId: 'poll_rt_1',
          totalVotes: 10,
          options: [
            PollResultOptionEntity(
                optionId: 'o1', text: 'Oui', votes: 6, percentage: 60),
            PollResultOptionEntity(
                optionId: 'o2', text: 'Non', votes: 4, percentage: 40),
          ],
        ),
      );

      final notifier = PollDetailNotifier(
        pollsRepo,
        'poll_rt_1',
        socketService: fakeSocket,
      );

      expect(fakeSocket.joinedPolls, ['poll_rt_1']);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      fakeSocket.pollResultsController.add(
        const PollResultsEntity(
          pollId: 'poll_rt_1',
          totalVotes: 15,
          options: [
            PollResultOptionEntity(
                optionId: 'o1', text: 'Oui', votes: 11, percentage: 73.3),
            PollResultOptionEntity(
                optionId: 'o2', text: 'Non', votes: 4, percentage: 26.7),
          ],
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.results?.totalVotes, 15);
      expect(notifier.state.poll?.totalVotes, 15);

      fakeSocket.pollLifecycleController.add(
        PollLifecycleEvent(
          pollId: 'poll_rt_1',
          status: 'closed',
          closedAt: DateTime.now(),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.poll?.isClosed, true);

      notifier.dispose();
      expect(fakeSocket.leftPolls, ['poll_rt_1']);
    });

    test(
        'PetitionDetailNotifier joins room on init, updates progress live, and leaves on dispose',
        () async {
      const petition = PetitionEntity(
        id: 'pet_rt_1',
        title: 'Pétition temps réel',
        description: 'Description',
        createdBy: 'u1',
        status: 'published',
        targetSignatures: 100,
        totalSignatures: 40,
      );

      when(() => petitionsRepo.getPetitionById('pet_rt_1'))
          .thenAnswer((_) async => petition);
      when(() => petitionsRepo.hasUserSigned('pet_rt_1'))
          .thenAnswer((_) async => false);

      final notifier = PetitionDetailNotifier(
        petitionsRepo,
        'pet_rt_1',
        socketService: fakeSocket,
      );

      expect(fakeSocket.joinedPetitions, ['pet_rt_1']);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      fakeSocket.petitionSignatureController.add(
        const PetitionSignatureEvent(
          petitionId: 'pet_rt_1',
          totalSignatures: 75,
          targetSignatures: 100,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.petition?.totalSignatures, 75);
      expect(notifier.state.petition?.progressPercent, 75.0);

      fakeSocket.petitionLifecycleController.add(
        PetitionLifecycleEvent(
          petitionId: 'pet_rt_1',
          status: 'closed',
          closedAt: DateTime.now(),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(notifier.state.petition?.isClosed, true);

      notifier.dispose();
      expect(fakeSocket.leftPetitions, ['pet_rt_1']);
    });

    test('List notifiers refresh on catalog:invalidate', () async {
      when(() => pollsRepo.getPublishedPolls(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            visibility: any(named: 'visibility'),
          )).thenAnswer(
        (_) async => const PollListResponseDto(polls: [], page: 1, limit: 20),
      );
      when(() => petitionsRepo.getPublishedPetitions(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            visibility: any(named: 'visibility'),
          )).thenAnswer(
        (_) async =>
            const PetitionListResponseDto(petitions: [], page: 1, limit: 20),
      );

      final pollsList = PollsListNotifier(pollsRepo, socketService: fakeSocket);
      final petitionsList =
          PetitionsListNotifier(petitionsRepo, socketService: fakeSocket);

      await Future<void>.delayed(Duration.zero);

      fakeSocket.catalogInvalidateController
          .add(const CatalogInvalidateEvent(resourceType: 'poll'));
      fakeSocket.catalogInvalidateController
          .add(const CatalogInvalidateEvent(resourceType: 'petition'));

      await Future<void>.delayed(Duration.zero);

      verify(() => pollsRepo.getPublishedPolls(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            visibility: any(named: 'visibility'),
          )).called(2);
      verify(() => petitionsRepo.getPublishedPetitions(
            page: any(named: 'page'),
            limit: any(named: 'limit'),
            visibility: any(named: 'visibility'),
          )).called(2);

      pollsList.dispose();
      petitionsList.dispose();
    });
  });
}

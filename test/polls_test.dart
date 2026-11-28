import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/core/l10n/generated/app_localizations.dart';
import 'package:sawty/features/polls/domain/entities/poll_entity.dart';
import 'package:sawty/features/polls/domain/entities/poll_results_entity.dart';
import 'package:sawty/features/polls/domain/entities/vote_entity.dart';
import 'package:sawty/features/polls/domain/entities/poll_participant_entity.dart';
import 'package:sawty/features/polls/data/dto/poll_dto.dart';
import 'package:sawty/features/polls/presentation/widgets/poll_card.dart';
import 'package:sawty/features/polls/presentation/widgets/poll_results_view.dart';

void main() {
  group('PollEntity & PollDto Tests', () {
    test('PollDto accurately deserializes backend JSON into PollEntity', () {
      final json = {
        '_id': 'poll_123',
        'title': 'Aménagement du parc central',
        'description': 'Consultation citoyenne sur les nouveaux espaces verts.',
        'createdBy': 'user_456',
        'options': [
          {'_id': 'opt_1', 'text': 'Zone sportive'},
          {'_id': 'opt_2', 'text': 'Espace enfants'},
          {'_id': 'opt_3', 'text': 'Jardin partagé'},
        ],
        'status': 'published',
        'visibility': 'public',
        'resultVisibility': 'immediate',
        'voterVisibility': 'hidden',
        'targetGroups': [],
        'includeSubgroups': false,
        'startAt': '2026-11-20T10:00:00.000Z',
        'endAt': '2026-12-31T23:59:59.000Z',
        'totalVotes': 42,
        'aiGenerated': false,
        'createdAt': '2026-11-20T09:00:00.000Z',
        'updatedAt': '2026-11-20T10:00:00.000Z',
      };

      final dto = PollDto.fromJson(json);
      final entity = dto.toEntity();

      expect(entity.id, 'poll_123');
      expect(entity.title, 'Aménagement du parc central');
      expect(entity.description, 'Consultation citoyenne sur les nouveaux espaces verts.');
      expect(entity.options.length, 3);
      expect(entity.options[0].text, 'Zone sportive');
      expect(entity.status, 'published');
      expect(entity.isPublished, true);
      expect(entity.isClosed, false);
      expect(entity.isOpenForVoting, true);
      expect(entity.hasImmediateResults, true);
      expect(entity.isVoterVisibilityHidden, true);
      expect(entity.totalVotes, 42);
    });

    test('PollEntity computes expired and closed states correctly', () {
      final closedPoll = PollEntity(
        id: 'closed_1',
        title: 'Sondage fermé',
        createdBy: 'user_1',
        options: const [
          PollOptionEntity(id: '1', text: 'Oui'),
          PollOptionEntity(id: '2', text: 'Non'),
        ],
        status: 'closed',
        endAt: DateTime.now().add(const Duration(days: 1)),
      );

      final expiredPoll = PollEntity(
        id: 'expired_1',
        title: 'Sondage expiré',
        createdBy: 'user_1',
        options: const [
          PollOptionEntity(id: '1', text: 'Oui'),
          PollOptionEntity(id: '2', text: 'Non'),
        ],
        status: 'published',
        endAt: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(closedPoll.isClosed, true);
      expect(closedPoll.isOpenForVoting, false);
      expect(expiredPoll.isExpired, true);
      expect(expiredPoll.isOpenForVoting, false);
    });
  });

  group('PollResultsEntity Tests', () {
    test('PollResultsEntity calculates percentages accurately', () {
      final json = {
        'pollId': 'poll_123',
        'totalVotes': 100,
        'options': [
          {'optionId': 'opt_1', 'text': 'Option A', 'votes': 60},
          {'optionId': 'opt_2', 'text': 'Option B', 'votes': 40},
        ],
      };

      final results = PollResultsEntity.fromJson(json);

      expect(results.pollId, 'poll_123');
      expect(results.totalVotes, 100);
      expect(results.options.length, 2);
      expect(results.options[0].percentage, 60.0);
      expect(results.options[1].percentage, 40.0);
    });
  });

  group('VoteEntity & ParticipantEntity Tests', () {
    test('VoteEntity deserializes correctly', () {
      final json = {
        '_id': 'vote_999',
        'poll': 'poll_123',
        'user': 'user_456',
        'selectedOption': 'opt_1',
        'createdAt': '2026-11-25T14:30:00.000Z',
      };

      final vote = VoteEntity.fromJson(json);

      expect(vote.id, 'vote_999');
      expect(vote.pollId, 'poll_123');
      expect(vote.userId, 'user_456');
      expect(vote.selectedOptionId, 'opt_1');
    });

    test('PollParticipantEntity formats display name correctly', () {
      final json = {
        '_id': 'part_1',
        'user': {
          '_id': 'user_10',
          'username': 'ahmed_k',
          'firstName': 'Ahmed',
          'lastName': 'Kabbaj',
        },
        'createdAt': '2026-11-25T12:00:00.000Z',
      };

      final participant = PollParticipantEntity.fromJson(json);

      expect(participant.id, 'part_1');
      expect(participant.userId, 'user_10');
      expect(participant.fullName, 'Ahmed Kabbaj');
      expect(participant.displayName, 'Ahmed Kabbaj');
    });
  });

  group('Poll Widgets Tests', () {
    Widget createLocalizedWidget(Widget child) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(body: child),
      );
    }

    testWidgets('PollCard renders title, options count and votes', (tester) async {
      final poll = PollEntity(
        id: 'poll_widget_test',
        title: 'Rénovation de la place centrale',
        description: 'Veuillez voter pour votre proposition préférée.',
        createdBy: 'user_1',
        options: const [
          PollOptionEntity(id: '1', text: 'Option 1'),
          PollOptionEntity(id: '2', text: 'Option 2'),
        ],
        status: 'published',
        visibility: 'public',
        endAt: DateTime.now().add(const Duration(days: 3)),
        totalVotes: 85,
      );

      await tester.pumpWidget(
        createLocalizedWidget(
          PollCard(
            poll: poll,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rénovation de la place centrale'), findsOneWidget);
      expect(find.text('Veuillez voter pour votre proposition préférée.'), findsOneWidget);
      expect(find.text('2 options'), findsOneWidget);
      expect(find.text('85 vote(s)'), findsOneWidget);
    });

    testWidgets('PollResultsView renders result options with percentages', (tester) async {
      const results = PollResultsEntity(
        pollId: 'poll_results_test',
        totalVotes: 50,
        options: [
          PollResultOptionEntity(
            optionId: 'opt_1',
            text: 'Transport public électrique',
            votes: 35,
            percentage: 70.0,
          ),
          PollResultOptionEntity(
            optionId: 'opt_2',
            text: 'Pistes cyclables',
            votes: 15,
            percentage: 30.0,
          ),
        ],
      );

      await tester.pumpWidget(
        createLocalizedWidget(
          const PollResultsView(results: results),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Résultats'), findsOneWidget);
      expect(find.text('Transport public électrique'), findsOneWidget);
      expect(find.text('70.0% (35)'), findsOneWidget);
      expect(find.text('Pistes cyclables'), findsOneWidget);
      expect(find.text('30.0% (15)'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/core/l10n/generated/app_localizations.dart';
import 'package:sawty/features/groups/domain/entities/group_entity.dart';
import 'package:sawty/features/notifications/domain/entities/notification_entity.dart';
import 'package:sawty/features/petitions/presentation/screens/create_petition_screen.dart';
import 'package:sawty/features/polls/presentation/screens/create_poll_screen.dart';
import 'package:sawty/features/profile/presentation/screens/settings_screen.dart';
import 'package:sawty/features/search/domain/entities/search_results_entity.dart';
import 'package:sawty/features/search/presentation/screens/search_screen.dart';
import 'package:sawty/features/ai/domain/entities/ai_suggestions.dart';
import 'package:sawty/features/polls/data/dto/poll_dto.dart';

void main() {
  group('GroupEntity Tests', () {
    test('GroupEntity deserializes correctly with membership info', () {
      final json = {
        '_id': 'grp_123',
        'name': 'Quartier Hassan Rabat',
        'slug': 'quartier-hassan-rabat',
        'description': 'Groupe des résidents du quartier Hassan.',
        'status': 'active',
        'visibility': 'public',
        'membershipPolicy': 'open',
        'memberCount': 42,
        'myMembership': {
          'status': 'active',
          'role': 'admin',
        },
      };

      final group = GroupEntity.fromJson(json);

      expect(group.id, 'grp_123');
      expect(group.name, 'Quartier Hassan Rabat');
      expect(group.slug, 'quartier-hassan-rabat');
      expect(group.isPublic, true);
      expect(group.isOpen, true);
      expect(group.memberCount, 42);
      expect(group.isMember, true);
      expect(group.userRole, 'admin');
    });

    test('GroupEntity defaults when membership is absent', () {
      final json = {
        '_id': 'grp_456',
        'name': 'Commission Transports',
        'slug': 'commission-transports',
        'visibility': 'private',
        'membershipPolicy': 'request',
        'memberCount': 10,
      };

      final group = GroupEntity.fromJson(json);

      expect(group.id, 'grp_456');
      expect(group.isPublic, false);
      expect(group.isOpen, false);
      expect(group.isMember, false);
      expect(group.userRole, isNull);
    });
  });

  group('NotificationEntity Tests', () {
    test('NotificationEntity deserializes from backend JSON', () {
      final json = {
        '_id': 'notif_1',
        'recipient': 'user_10',
        'actor': 'user_20',
        'type': 'group_poll_published',
        'title': 'Nouveau vote dans votre groupe',
        'message': 'Consultation sur le tri sélectif.',
        'relatedEntity': {
          'entityType': 'poll',
          'entityId': 'poll_99',
        },
        'isRead': false,
        'createdAt': '2026-11-26T12:00:00.000Z',
      };

      final notif = NotificationEntity.fromJson(json);

      expect(notif.id, 'notif_1');
      expect(notif.recipient, 'user_10');
      expect(notif.actor, 'user_20');
      expect(notif.type, 'group_poll_published');
      expect(notif.title, 'Nouveau vote dans votre groupe');
      expect(notif.entityType, 'poll');
      expect(notif.entityId, 'poll_99');
      expect(notif.isRead, false);
      expect(notif.createdAt, isNotNull);
    });

    test('NotificationEntity copyWith toggles read status correctly', () {
      const notif = NotificationEntity(
        id: 'n_1',
        recipient: 'u_1',
        type: 'general',
        title: 'Info',
        message: 'Message test',
        isRead: false,
      );

      final updated = notif.copyWith(isRead: true);

      expect(updated.id, notif.id);
      expect(updated.isRead, true);
    });
  });

  group('Phase 6 Widget Tests', () {
    Widget createLocalizedWidget(Widget child) {
      return ProviderScope(
        child: MaterialApp(
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: child,
        ),
      );
    }

    testWidgets('CreatePollScreen renders input fields and option rows', (tester) async {
      await tester.pumpWidget(createLocalizedWidget(const CreatePollScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Question ou titre'), findsOneWidget);
      expect(find.text('Description (facultative)'), findsOneWidget);
      expect(find.text('Options de vote'), findsOneWidget);
      expect(find.text('Ajouter une option'), findsOneWidget);
      expect(find.text('Date de fin'), findsOneWidget);
      expect(find.text('Créer un sondage'), findsWidgets);
    });

    testWidgets('CreatePetitionScreen renders title, description, and target inputs', (tester) async {
      await tester.pumpWidget(createLocalizedWidget(const CreatePetitionScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Titre de la pétition'), findsOneWidget);
      expect(find.text('Description détaillée'), findsOneWidget);
      expect(find.text('Objectif de signatures'), findsOneWidget);
      expect(find.text('Lancer une pétition'), findsWidgets);
    });

    testWidgets('SettingsScreen displays language options', (tester) async {
      await tester.pumpWidget(createLocalizedWidget(const SettingsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Paramètres'), findsOneWidget);
      expect(find.text('Langue'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(find.text('العربية (Arabe)'), findsOneWidget);
      expect(find.text('English (Anglais)'), findsOneWidget);
      expect(find.text('À propos de SAWTY'), findsOneWidget);
    });

    testWidgets('Create screens show AI assistant banners and SearchScreen renders', (tester) async {
      await tester.pumpWidget(createLocalizedWidget(const CreatePollScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Assistant IA SAWTY'), findsOneWidget);
      expect(find.text('Suggérer'), findsOneWidget);

      await tester.pumpWidget(createLocalizedWidget(const SearchScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Recherche globale SAWTY'), findsOneWidget);
    });
  });

  group('Search & AI Entity Tests', () {
    test('SearchResultsEntity parses polls, petitions, and groups', () {
      final results = SearchResultsEntity.fromJson({
        'polls': [
          {
            '_id': 'poll_1',
            'title': 'Transport urbain',
            'options': [
              {'_id': 'o1', 'text': 'Bus'},
              {'_id': 'o2', 'text': 'Tram'},
            ],
            'status': 'published',
            'visibility': 'public',
            'endAt': '2027-01-01T00:00:00.000Z',
          }
        ],
        'petitions': [
          {
            '_id': 'pet_1',
            'title': 'Plus d\'espaces verts',
            'description': 'Description détaillée de la pétition citoyenne.',
            'status': 'published',
            'visibility': 'public',
          }
        ],
        'groups': [
          {
            '_id': 'grp_1',
            'name': 'EST Casablanca',
            'slug': 'est-casablanca',
          }
        ],
      });

      expect(results.isEmpty, false);
      expect(results.totalCount, 3);
      expect(results.polls.first.title, 'Transport urbain');
      expect(results.petitions.first.title, 'Plus d\'espaces verts');
      expect(results.groups.first.name, 'EST Casablanca');
    });

    test('AI suggestion DTOs parse correctly', () {
      final poll = AiPollSuggestion.fromJson({
        'title': 'Priorité campus',
        'description': 'Choisissez la priorité.',
        'options': ['Wi-Fi', 'Bibliothèque', 'Sport'],
      });
      expect(poll.title, 'Priorité campus');
      expect(poll.options.length, 3);

      final petition = AiPetitionSuggestion.fromJson({
        'title': 'Éclairage public',
        'description': 'Installer des lampadaires LED dans le quartier.',
      });
      expect(petition.title, 'Éclairage public');
      expect(petition.description, contains('LED'));
    });

    test('Same-day future endAt keeps poll open and parses as local time', () {
      final futureToday = DateTime.now().add(const Duration(hours: 3)).toUtc();
      final poll = PollDto.fromJson({
        '_id': 'p_today',
        'title': 'Vote du jour',
        'options': [
          {'_id': 'o1', 'text': 'Oui'},
          {'_id': 'o2', 'text': 'Non'},
        ],
        'status': 'published',
        'visibility': 'public',
        'endAt': futureToday.toIso8601String(),
      }).toEntity();

      expect(poll.endAt.isUtc, false);
      expect(poll.isExpired, false);
      expect(poll.isOpenForVoting, true);
    });
  });
}

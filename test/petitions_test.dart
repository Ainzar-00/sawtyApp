import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/core/l10n/generated/app_localizations.dart';
import 'package:sawty/features/petitions/domain/entities/petition_entity.dart';
import 'package:sawty/features/petitions/domain/entities/signature_entity.dart';
import 'package:sawty/features/petitions/data/dto/petition_dto.dart';
import 'package:sawty/features/petitions/presentation/widgets/petition_card.dart';
import 'package:sawty/features/petitions/presentation/widgets/petition_progress_bar.dart';

void main() {
  group('PetitionEntity Tests', () {
    test('PetitionEntity.fromJson deserializes backend JSON correctly', () {
      final json = {
        '_id': 'pet_123',
        'title': 'Réforme du transport scolaire',
        'description': 'Pétition pour améliorer le transport scolaire dans la commune.',
        'createdBy': {'_id': 'user_456', 'username': 'fatima_z'},
        'status': 'published',
        'visibility': 'public',
        'targetGroups': [],
        'includeSubgroups': false,
        'startAt': '2026-11-01T10:00:00.000Z',
        'endAt': '2026-12-31T23:59:59.000Z',
        'targetSignatures': 500,
        'totalSignatures': 123,
        'createdAt': '2026-11-01T09:00:00.000Z',
        'updatedAt': '2026-11-20T10:00:00.000Z',
      };

      final entity = PetitionEntity.fromJson(json);

      expect(entity.id, 'pet_123');
      expect(entity.title, 'Réforme du transport scolaire');
      expect(entity.description, 'Pétition pour améliorer le transport scolaire dans la commune.');
      expect(entity.createdBy, 'user_456');
      expect(entity.status, 'published');
      expect(entity.visibility, 'public');
      expect(entity.isPublished, true);
      expect(entity.targetSignatures, 500);
      expect(entity.totalSignatures, 123);
      expect(entity.isOpenForSigning, true);
    });

    test('PetitionEntity computes isOpenForSigning, progressPercent, targetReached, and isExpired correctly', () {
      final openPetition = PetitionEntity(
        id: 'open_1',
        title: 'Open',
        description: '',
        createdBy: 'u1',
        status: 'published',
        endAt: DateTime.now().add(const Duration(days: 10)),
        targetSignatures: 100,
        totalSignatures: 50,
      );

      expect(openPetition.isOpenForSigning, true);
      expect(openPetition.progressPercent, 50.0);
      expect(openPetition.targetReached, false);

      final reachedPetition = PetitionEntity(
        id: 'reached_1',
        title: 'Reached',
        description: '',
        createdBy: 'u1',
        status: 'published',
        endAt: DateTime.now().add(const Duration(days: 5)),
        targetSignatures: 200,
        totalSignatures: 200,
      );

      expect(reachedPetition.targetReached, true);
      expect(reachedPetition.progressPercent, 100.0);

      final expiredPetition = PetitionEntity(
        id: 'expired_1',
        title: 'Expired',
        description: '',
        createdBy: 'u1',
        status: 'published',
        endAt: DateTime.now().subtract(const Duration(days: 1)),
        targetSignatures: 100,
        totalSignatures: 30,
      );

      expect(expiredPetition.isExpired, true);
      expect(expiredPetition.isOpenForSigning, false);

      // null endAt — should not be expired and should be open
      const noEndPetition = PetitionEntity(
        id: 'no_end',
        title: 'No end date',
        description: '',
        createdBy: 'u1',
        status: 'published',
        targetSignatures: 0,
        totalSignatures: 10,
      );

      expect(noEndPetition.isExpired, false);
      expect(noEndPetition.isOpenForSigning, true);
      expect(noEndPetition.hasTarget, false);
      expect(noEndPetition.progressPercent, 0.0);
    });
  });

  group('SignatureEntity Tests', () {
    test('SignatureEntity.fromJson deserializes correctly', () {
      final json = {
        '_id': 'sig_001',
        'petition': 'pet_123',
        'user': 'user_456',
        'createdAt': '2026-11-25T14:30:00.000Z',
      };

      final signature = SignatureEntity.fromJson(json);

      expect(signature.id, 'sig_001');
      expect(signature.petitionId, 'pet_123');
      expect(signature.userId, 'user_456');
      expect(signature.createdAt, isNotNull);
    });
  });

  group('PetitionSignatoryEntity Tests', () {
    test('PetitionSignatoryEntity formats displayName correctly', () {
      final json = {
        '_id': 'entry_1',
        'user': {
          '_id': 'user_10',
          'username': 'karim_b',
          'firstName': 'Karim',
          'lastName': 'Bennani',
        },
        'createdAt': '2026-11-25T12:00:00.000Z',
      };

      final signatory = PetitionSignatoryEntity.fromJson(json);

      expect(signatory.id, 'entry_1');
      expect(signatory.userId, 'user_10');
      expect(signatory.fullName, 'Karim Bennani');
      expect(signatory.displayName, 'Karim Bennani');
    });

    test('PetitionSignatoryEntity falls back to @username when name is empty', () {
      final json = {
        '_id': 'entry_2',
        'user': {
          '_id': 'user_11',
          'username': 'anon_user',
          'firstName': '',
          'lastName': '',
        },
      };

      final signatory = PetitionSignatoryEntity.fromJson(json);
      expect(signatory.displayName, '@anon_user');
    });
  });

  group('PetitionListResponseDto Tests', () {
    test('PetitionListResponseDto parses list of petitions', () {
      final json = {
        'petitions': [
          {
            '_id': 'pet_1',
            'title': 'Pétition 1',
            'description': 'Desc 1',
            'createdBy': 'user_1',
            'status': 'published',
            'visibility': 'public',
            'targetSignatures': 100,
            'totalSignatures': 50,
          },
          {
            '_id': 'pet_2',
            'title': 'Pétition 2',
            'description': 'Desc 2',
            'createdBy': 'user_2',
            'status': 'published',
            'visibility': 'groups',
            'targetGroups': [{'_id': 'grp_1'}],
            'targetSignatures': 0,
            'totalSignatures': 20,
          },
        ],
        'page': 1,
        'limit': 20,
        'total': 2,
      };

      final dto = PetitionListResponseDto.fromJson(json);

      expect(dto.petitions.length, 2);
      expect(dto.petitions[0].id, 'pet_1');
      expect(dto.petitions[0].title, 'Pétition 1');
      expect(dto.petitions[0].targetSignatures, 100);
      expect(dto.petitions[1].id, 'pet_2');
      expect(dto.petitions[1].isGroupPetition, true);
      expect(dto.petitions[1].targetGroups, ['grp_1']);
      expect(dto.page, 1);
      expect(dto.limit, 20);
      expect(dto.total, 2);
    });
  });

  group('Petition Widgets Tests', () {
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
        home: Scaffold(body: SingleChildScrollView(child: child)),
      );
    }

    testWidgets('PetitionCard renders title, signatures count and progress bar', (tester) async {
      final petition = PetitionEntity(
        id: 'pet_widget_test',
        title: 'Amélioration des espaces verts',
        description: 'Pétition pour plus de parcs dans la ville.',
        createdBy: 'user_1',
        status: 'published',
        visibility: 'public',
        endAt: DateTime.now().add(const Duration(days: 30)),
        targetSignatures: 1000,
        totalSignatures: 350,
      );

      await tester.pumpWidget(
        createLocalizedWidget(
          PetitionCard(
            petition: petition,
            onTap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Amélioration des espaces verts'), findsOneWidget);
      expect(find.text('Pétition pour plus de parcs dans la ville.'), findsOneWidget);
      expect(find.text('350 signature(s)'), findsOneWidget);
      // Progress bar should show "350 sur 1000 signatures"
      expect(find.text('350 sur 1000 signatures'), findsOneWidget);
      expect(find.text('35%'), findsOneWidget);
    });

    testWidgets('PetitionProgressBar renders percentage and progress text', (tester) async {
      const petition = PetitionEntity(
        id: 'progress_test',
        title: 'Test',
        description: '',
        createdBy: 'u1',
        status: 'published',
        targetSignatures: 200,
        totalSignatures: 150,
      );

      await tester.pumpWidget(
        createLocalizedWidget(
          const PetitionProgressBar(petition: petition),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('150 sur 200 signatures'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
    });
  });
}

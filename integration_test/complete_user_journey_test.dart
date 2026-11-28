import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sawty/app.dart';
import 'package:sawty/core/storage/secure_storage_service.dart';

const _apiHost = String.fromEnvironment('API_HOST');
const _adminEmail = String.fromEnvironment('SAWTY_TEST_ADMIN_EMAIL');
const _adminPassword = String.fromEnvironment('SAWTY_TEST_ADMIN_PASSWORD');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'admin can navigate through the complete user-facing journey',
    (tester) async {
      expect(_apiHost, isNotEmpty,
          reason: 'Provide API_HOST with --dart-define.');
      expect(
        _adminEmail,
        isNotEmpty,
        reason: 'Provide SAWTY_TEST_ADMIN_EMAIL with --dart-define.',
      );
      expect(
        _adminPassword,
        isNotEmpty,
        reason: 'Provide SAWTY_TEST_ADMIN_PASSWORD with --dart-define.',
      );

      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('sawty_app_language', 'fr');

      final storageContainer = ProviderContainer();
      await storageContainer.read(secureStorageServiceProvider).clearAll();
      storageContainer.dispose();

      await tester.pumpWidget(const ProviderScope(child: SawtyApp()));
      await _pumpUntilFound(
        tester,
        find.widgetWithText(ElevatedButton, 'Connexion'),
      );

      await tester.enterText(find.byType(TextFormField).at(0), _adminEmail);
      await tester.enterText(find.byType(TextFormField).at(1), _adminPassword);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Connexion'));
      await _pumpUntilFound(tester, find.byType(NavigationBar));

      expect(find.text('Sondages'), findsOneWidget);
      await tester.tap(find.text('Pétitions'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Pétitions'), findsOneWidget);

      await tester.tap(find.byTooltip('Rechercher...'));
      await _pumpUntilFound(tester, find.text('Recherche globale SAWTY'));
      expect(find.byType(TextField), findsOneWidget);
      tester.testTextInput.hide();
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.byType(FloatingActionButton));
      await _pumpUntilFound(tester, find.text('Créer un sondage'));
      await tester.tap(find.text('Créer un sondage'));
      await _pumpUntilFound(tester, find.text('Question ou titre'));
      expect(find.text('Assistant IA SAWTY'), findsOneWidget);
      await tester.ensureVisible(find.text('Suggérer').first);
      await tester.tap(find.text('Suggérer').first);
      await _pumpUntilFound(
        tester,
        find.text('Assistant IA • Suggérer un sondage'),
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.byType(FloatingActionButton));
      await _pumpUntilFound(tester, find.text('Lancer une pétition'));
      await tester.tap(find.text('Lancer une pétition'));
      await _pumpUntilFound(tester, find.text('Titre de la pétition'));
      expect(find.text('Assistant IA SAWTY'), findsOneWidget);
      await tester.ensureVisible(find.text('Suggérer').first);
      await tester.tap(find.text('Suggérer').first);
      await _pumpUntilFound(
        tester,
        find.text('Assistant IA • Rédiger une pétition'),
      );
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await _tapNavigationDestination(tester, 'Groupes');
      await _pumpUntilFound(tester, find.text('Mes groupes'));

      await _tapNavigationDestination(tester, 'Notifications');
      await _pumpSomeFrames(tester);

      await _tapNavigationDestination(tester, 'Profil');
      await _pumpUntilFound(tester, find.text('Modifier le profil'));

      await tester.ensureVisible(find.text('Modifier le profil'));
      await tester.tap(find.text('Modifier le profil'));
      await _pumpUntilFound(tester, find.text('Modifier mon profil'));
      expect(find.byType(TextFormField), findsWidgets);
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.text('Mon contenu citoyen'));
      await tester.tap(find.text('Mon contenu citoyen'));
      await _pumpUntilFound(tester, find.text('Mon contenu citoyen'));
      expect(find.text('Mes sondages'), findsOneWidget);
      expect(find.text('Mes pétitions'), findsOneWidget);
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.text('Sécurité'));
      await tester.tap(find.text('Sécurité'));
      await _pumpUntilFound(tester, find.text('Changer de mot de passe'));
      expect(find.byType(TextFormField), findsNWidgets(3));
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.text('Paramètres'));
      await tester.tap(find.text('Paramètres'));
      await _pumpUntilFound(tester, find.text('À propos de SAWTY'));
      await tester.tap(find.text('English (Anglais)'));
      await _pumpUntilFound(tester, find.text('Settings'));
      await tester.tap(find.text('Français'));
      await _pumpUntilFound(tester, find.text('Paramètres'));
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.text('Activation des comptes'));
      await tester.tap(find.text('Activation des comptes'));
      await _pumpUntilFound(tester, find.text('En attente'));
      expect(find.text('Actifs'), findsOneWidget);
      expect(find.text('Suspendus'), findsOneWidget);
      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.ensureVisible(find.text('Déconnexion'));
      await tester.tap(find.text('Déconnexion'));
      await _pumpUntilFound(
        tester,
        find.widgetWithText(ElevatedButton, 'Connexion'),
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

Future<void> _tapNavigationDestination(
  WidgetTester tester,
  String label,
) async {
  final destination = find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );
  expect(destination, findsOneWidget);
  await tester.tap(destination);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int attempts = 40,
}) async {
  for (var attempt = 0; attempt < attempts; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 250));
  }
  expect(finder, findsOneWidget);
}

Future<void> _pumpSomeFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

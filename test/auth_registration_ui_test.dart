import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/core/l10n/generated/app_localizations.dart';
import 'package:sawty/features/auth/data/dto/auth_response_dto.dart';
import 'package:sawty/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:sawty/features/auth/domain/entities/user_entity.dart';
import 'package:sawty/features/auth/domain/repositories/auth_repository.dart';
import 'package:sawty/features/auth/presentation/screens/register_screen.dart';

void main() {
  testWidgets(
    'pending activation dialog title fits on a narrow screen after registration',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(_PendingAuthRepository()),
          ],
          child: const MaterialApp(
            locale: Locale('fr'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: RegisterScreen(),
          ),
        ),
      );

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'ui_tester');
      await tester.enterText(fields.at(1), 'Test');
      await tester.enterText(fields.at(2), 'User');
      await tester.enterText(fields.at(3), 'ui-tester@example.com');
      await tester.enterText(fields.at(4), 'Password123');

      final registerButton = find.widgetWithText(ElevatedButton, 'Inscription');
      await tester.ensureVisible(registerButton);
      await tester.tap(registerButton);
      await tester.pumpAndSettle();

      expect(find.text("Compte en attente d'activation"), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _PendingAuthRepository implements AuthRepository {
  static const _pendingUser = UserEntity(
    id: 'pending-user',
    username: 'ui_tester',
    firstName: 'Test',
    lastName: 'User',
    email: 'ui-tester@example.com',
    status: 'pending',
  );

  @override
  Future<UserEntity> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    return _pendingUser;
  }

  @override
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    return const AuthResponseDto(user: _pendingUser);
  }

  @override
  Future<UserEntity?> getCurrentUser() async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<bool> isAuthenticated() async => false;

  @override
  Future<String?> getUserStatus() async => null;
}

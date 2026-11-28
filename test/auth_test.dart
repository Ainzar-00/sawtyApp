import 'package:flutter_test/flutter_test.dart';
import 'package:sawty/features/auth/domain/entities/user_entity.dart';
import 'package:sawty/features/auth/data/dto/auth_response_dto.dart';

void main() {
  group('UserEntity Tests', () {
    test('UserEntity deserializes from backend JSON accurately', () {
      final json = {
        '_id': '65f1a2b3c4d5e6f7a8b9c0d1',
        'username': 'fatima_civic',
        'firstName': 'Fatima',
        'lastName': 'Amrani',
        'email': 'fatima@sawty.ma',
        'globalRole': 'user',
        'status': 'active',
        'isEmailVerified': true,
        'language': 'fr',
      };

      final user = UserEntity.fromJson(json);

      expect(user.id, '65f1a2b3c4d5e6f7a8b9c0d1');
      expect(user.username, 'fatima_civic');
      expect(user.fullName, 'Fatima Amrani');
      expect(user.email, 'fatima@sawty.ma');
      expect(user.status, 'active');
      expect(user.isSuspended, false);
      expect(user.isPending, false);
      expect(user.isAdmin, false);
    });

    test('UserEntity detects suspended and pending status', () {
      final suspendedUser = UserEntity.fromJson({
        '_id': '123',
        'username': 'suspended_user',
        'firstName': 'Test',
        'lastName': 'User',
        'email': 'suspended@sawty.ma',
        'status': 'suspended',
      });

      final pendingUser = UserEntity.fromJson({
        '_id': '456',
        'username': 'pending_user',
        'firstName': 'Test',
        'lastName': 'User',
        'email': 'pending@sawty.ma',
        'status': 'pending',
      });

      expect(suspendedUser.isSuspended, true);
      expect(pendingUser.isPending, true);
    });
  });

  group('AuthResponseDto Tests', () {
    test('AuthResponseDto extracts token and user correctly', () {
      final json = {
        'accessToken': 'header.payload.signature',
        'user': {
          '_id': '123',
          'username': 'citoyen',
          'firstName': 'Ali',
          'lastName': 'Alami',
          'email': 'ali@sawty.ma',
          'status': 'active',
        }
      };

      final dto = AuthResponseDto.fromJson(
        json,
        refreshTokenFromHeader: 'cookie_refresh_token_123',
      );

      expect(dto.accessToken, 'header.payload.signature');
      expect(dto.refreshToken, 'cookie_refresh_token_123');
      expect(dto.user.username, 'citoyen');
      expect(dto.user.fullName, 'Ali Alami');
    });
  });
}

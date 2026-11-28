import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';
import 'auth_state.dart';

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _quickLocalCheck();
  }

  /// Fast local-only auth check for instant routing (no network).
  /// The heavy /auth/me call is deferred to [refreshUserFromServer].
  Future<void> _quickLocalCheck() async {
    try {
      final isAuth = await _repository.isAuthenticated();
      if (!isAuth) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      final status = await _repository.getUserStatus();
      if (status == 'suspended') {
        state = state.copyWith(status: AuthStatus.suspended);
        return;
      }
      if (status == 'pending') {
        state = state.copyWith(status: AuthStatus.pending);
        return;
      }

      // Token exists and status is active → go home instantly
      state = state.copyWith(status: AuthStatus.authenticated);
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Called AFTER the home screen is already visible to fetch fresh user data.
  Future<void> refreshUserFromServer() async {
    try {
      final user = await _repository.getCurrentUser();
      if (!mounted) return;
      if (user != null) {
        if (user.isSuspended) {
          state = state.copyWith(status: AuthStatus.suspended, user: user);
        } else if (user.isPending) {
          state = state.copyWith(status: AuthStatus.pending, user: user);
        } else {
          state = state.copyWith(status: AuthStatus.authenticated, user: user);
        }
      }
    } catch (_) {
      // Silently fail – the user is already on the home screen
    }
  }

  /// Legacy full check (kept for pull-to-refresh or explicit recheck).
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final isAuth = await _repository.isAuthenticated();
      if (!isAuth) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      final user = await _repository.getCurrentUser();
      if (user != null) {
        if (user.isSuspended) {
          state = state.copyWith(status: AuthStatus.suspended, user: user);
        } else if (user.isPending) {
          state = state.copyWith(status: AuthStatus.pending, user: user);
        } else {
          state = state.copyWith(status: AuthStatus.authenticated, user: user);
        }
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null, errorCode: null);
    try {
      final response = await _repository.login(email: email, password: password);
      final user = response.user;

      if (user.isSuspended) {
        state = state.copyWith(status: AuthStatus.suspended, user: user);
        return false;
      } else if (user.isPending) {
        state = state.copyWith(status: AuthStatus.pending, user: user);
        return false;
      }

      state = state.copyWith(status: AuthStatus.authenticated, user: user);
      return true;
    } on AppException catch (e) {
      if (e.isSuspended) {
        state = state.copyWith(
          status: AuthStatus.suspended,
          errorCode: e.code,
          errorMessage: e.message,
        );
      } else if (e.isPending) {
        state = state.copyWith(
          status: AuthStatus.pending,
          errorCode: e.code,
          errorMessage: e.message,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.error,
          errorCode: e.code,
          errorMessage: e.message,
        );
      }
      return false;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
      return false;
    }
  }

  Future<UserEntity?> register({
    required String username,
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null, errorCode: null);
    try {
      final user = await _repository.register(
        username: username,
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

      // Attempt automatic login after successful registration
      try {
        final loginResponse = await _repository.login(email: email, password: password);
        if (loginResponse.user.isSuspended) {
          state = state.copyWith(status: AuthStatus.suspended, user: loginResponse.user);
        } else if (loginResponse.user.isPending) {
          state = state.copyWith(status: AuthStatus.pending, user: loginResponse.user);
        } else {
          state = state.copyWith(status: AuthStatus.authenticated, user: loginResponse.user);
        }
      } on AppException catch (loginErr) {
        if (loginErr.isPending) {
          state = state.copyWith(status: AuthStatus.pending, user: user);
        } else {
          state = state.copyWith(status: AuthStatus.unauthenticated, user: user);
        }
      }

      return user;
    } on AppException catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorCode: e.code,
        errorMessage: e.message,
      );
      return null;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'An unexpected error occurred during registration.',
      );
      return null;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(errorMessage: null, errorCode: null);
  }
}

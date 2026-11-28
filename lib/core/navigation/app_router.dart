import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../network/dio_client.dart';
import 'routes.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/suspended_screen.dart';
import '../../features/home/presentation/screens/home_shell_screen.dart';
import '../../features/polls/presentation/screens/poll_detail_screen.dart';
import '../../features/polls/presentation/screens/create_poll_screen.dart';
import '../../features/petitions/presentation/screens/petition_detail_screen.dart';
import '../../features/petitions/presentation/screens/create_petition_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/my_content_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/admin/presentation/screens/admin_users_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authEventNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      if (authNotifier.isSuspended) {
        if (state.matchedLocation != AppRoutes.suspended) {
          return AppRoutes.suspended;
        }
      }
      if (authNotifier.isUnauthenticated) {
        if (state.matchedLocation != AppRoutes.login &&
            state.matchedLocation != AppRoutes.register &&
            state.matchedLocation != AppRoutes.splash) {
          return AppRoutes.login;
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.suspended,
        builder: (context, state) => const SuspendedScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeShellScreen(),
      ),
      GoRoute(
        path: AppRoutes.createPoll,
        builder: (context, state) => const CreatePollScreen(),
      ),
      GoRoute(
        path: '/polls/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return PollDetailScreen(pollId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.createPetition,
        builder: (context, state) => const CreatePetitionScreen(),
      ),
      GoRoute(
        path: '/petitions/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return PetitionDetailScreen(petitionId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.myContent,
        builder: (context, state) => const MyContentScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminUsers,
        builder: (context, state) => const AdminUsersScreen(),
      ),
    ],
  );
});

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String suspended = '/suspended';

  // Shell Tabs
  static const String home = '/home';
  static const String groups = '/groups';
  static const String notifications = '/notifications';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/password';
  static const String myContent = '/profile/my-content';
  static const String settings = '/settings';

  // Search & Admin
  static const String search = '/search';
  static const String adminUsers = '/admin/users';

  // Polls
  static const String createPoll = '/polls/create';
  static String pollDetail(String id) => '/polls/$id';
  static String editPoll(String id) => '/polls/$id/edit';

  // Petitions
  static const String createPetition = '/petitions/create';
  static String petitionDetail(String id) => '/petitions/$id';
  static String editPetition(String id) => '/petitions/$id/edit';
}

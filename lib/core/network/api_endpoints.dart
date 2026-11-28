class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';

  // Users
  static String userPublicProfile(String id) => '/users/$id';
  static const String userUpdateProfile = '/users/me';
  static const String userChangePassword = '/users/me/password';
  static const String userSettings = '/users/me/settings';

  // Polls
  static const String polls = '/polls';
  static const String myPolls = '/polls/me';
  static String pollById(String id) => '/polls/$id';
  static String pollPublish(String id) => '/polls/$id/publish';
  static String pollClose(String id) => '/polls/$id/close';
  static String pollVote(String id) => '/polls/$id/vote';
  static String pollMyVote(String id) => '/polls/$id/my-vote';
  static String pollResults(String id) => '/polls/$id/results';
  static String pollParticipants(String id) => '/polls/$id/participants';

  // Petitions
  static const String petitions = '/petitions';
  static const String myPetitions = '/petitions/me';
  static String petitionById(String id) => '/petitions/$id';
  static String petitionPublish(String id) => '/petitions/$id/publish';
  static String petitionClose(String id) => '/petitions/$id/close';
  static String petitionSign(String id) => '/petitions/$id/sign';
  static String petitionMySignature(String id) => '/petitions/$id/my-signature';
  static String petitionSignatures(String id) => '/petitions/$id/signatures';

  // Groups
  static const String groups = '/groups';
  static const String myGroups = '/groups/me';
  static String groupById(String id) => '/groups/$id';
  static String groupJoin(String id) => '/groups/$id/join';
  static String groupLeave(String id) => '/groups/$id/leave';
  static String groupMembers(String id) => '/groups/$id/members';
  static String groupSubgroups(String id) => '/groups/$id/subgroups';
  static String groupMyMembership(String id) => '/groups/$id/my-membership';
  static String groupContent(String id) => '/groups/$id/content';

  // Notifications
  static const String notifications = '/notifications';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
  static const String notificationsMarkAllRead = '/notifications/read-all';

  // Search
  static const String search = '/search';

  // AI
  static const String aiGeneratePoll = '/ai/generate-poll';
  static const String aiGeneratePetition = '/ai/generate-petition';
  static const String aiImproveText = '/ai/improve-text';

  // Admin
  static const String adminUsers = '/admin/users';
  static String adminUserStatus(String id) => '/admin/users/$id/status';
}

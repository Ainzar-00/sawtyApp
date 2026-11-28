// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SAWTY';

  @override
  String get appSlogan => 'My voice is heard';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_confirm => 'Confirm';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_close => 'Close';

  @override
  String get common_loading => 'Loading...';

  @override
  String get common_error => 'An error occurred';

  @override
  String get common_offline => 'No internet connection';

  @override
  String get common_pullToRefresh => 'Pull to refresh';

  @override
  String get common_seeAll => 'See all';

  @override
  String get common_search => 'Search...';

  @override
  String get common_filter => 'Filter';

  @override
  String get common_all => 'All';

  @override
  String get common_active => 'Active';

  @override
  String get common_closed => 'Closed';

  @override
  String get common_draft => 'Draft';

  @override
  String get nav_home => 'Home';

  @override
  String get nav_polls => 'Polls';

  @override
  String get nav_petitions => 'Petitions';

  @override
  String get nav_groups => 'Groups';

  @override
  String get nav_notifications => 'Notifications';

  @override
  String get nav_profile => 'Profile';

  @override
  String get auth_login => 'Login';

  @override
  String get auth_register => 'Register';

  @override
  String get auth_email => 'Email address';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_username => 'Username';

  @override
  String get auth_firstName => 'First name';

  @override
  String get auth_lastName => 'Last name';

  @override
  String get auth_loginSubtitle => 'Sign in to make your voice heard';

  @override
  String get auth_registerSubtitle => 'Create your SAWTY citizen account';

  @override
  String get auth_noAccount => 'Don\'t have an account? Sign up';

  @override
  String get auth_hasAccount => 'Already have an account? Sign in';

  @override
  String get auth_logout => 'Logout';

  @override
  String get auth_logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get auth_accountSuspended => 'Account Suspended';

  @override
  String get auth_accountSuspendedMsg =>
      'Your account has been suspended by an administrator. Please contact support for assistance.';

  @override
  String get auth_accountPending => 'Account Pending Activation';

  @override
  String get auth_accountPendingMsg =>
      'Your account is awaiting approval from an administrator. No email verification link is required — an admin will activate your access shortly.';

  @override
  String get auth_invalidCredentials => 'Invalid email or password.';

  @override
  String get auth_duplicateUser => 'This email or username is already taken.';

  @override
  String get poll_createTitle => 'Create a Poll';

  @override
  String get poll_editTitle => 'Edit Poll';

  @override
  String get poll_question => 'Question or title';

  @override
  String get poll_description => 'Description (optional)';

  @override
  String get poll_options => 'Vote options';

  @override
  String get poll_addOption => 'Add an option';

  @override
  String get poll_endDate => 'End date';

  @override
  String get poll_vote => 'Vote';

  @override
  String get poll_voted => 'Voted';

  @override
  String get poll_results => 'Results';

  @override
  String poll_totalVotes(int count) {
    return '$count vote(s)';
  }

  @override
  String get poll_voteSuccess => 'Your vote has been cast successfully!';

  @override
  String get poll_alreadyVoted => 'You have already voted in this poll.';

  @override
  String get poll_closedNotice => 'This poll is closed.';

  @override
  String get poll_resultsAfterClosure =>
      'Results will be available once the poll is closed.';

  @override
  String get poll_voteToSeeResults => 'Vote to view live results.';

  @override
  String get poll_participants => 'Participants';

  @override
  String get poll_participantsHidden =>
      'Participant identities are hidden for this poll.';

  @override
  String get poll_empty => 'No polls found.';

  @override
  String get poll_publish => 'Publish Poll';

  @override
  String get poll_close => 'Close Poll';

  @override
  String get petition_createTitle => 'Start a Petition';

  @override
  String get petition_title => 'Petition title';

  @override
  String get petition_description => 'Detailed description';

  @override
  String get petition_targetSignatures => 'Target signatures';

  @override
  String get petition_sign => 'Sign Petition';

  @override
  String get petition_signed => 'Signed';

  @override
  String get petition_signSuccess =>
      'Your signature has been registered successfully!';

  @override
  String get petition_alreadySigned => 'You have already signed this petition.';

  @override
  String petition_progress(int current, int target) {
    return '$current of $target signatures';
  }

  @override
  String petition_totalSignatures(int count) {
    return '$count signature(s)';
  }

  @override
  String get petition_closedNotice => 'This petition is closed.';

  @override
  String get petition_empty => 'No petitions found.';

  @override
  String get petition_publish => 'Publish Petition';

  @override
  String get petition_close => 'Close Petition';

  @override
  String get profile_settings => 'Settings';

  @override
  String get profile_language => 'Language';

  @override
  String get profile_french => 'Français (French)';

  @override
  String get profile_arabic => 'العربية (Arabic)';

  @override
  String get profile_english => 'English';

  @override
  String get profile_myActivity => 'My Activity';

  @override
  String get profile_myPolls => 'My Polls';

  @override
  String get profile_myPetitions => 'My Petitions';

  @override
  String get profile_myGroups => 'My Groups';

  @override
  String get realtime_connected => 'Real-time connected';

  @override
  String get realtime_reconnecting => 'Reconnecting real-time...';

  @override
  String get realtime_disconnected => 'Real-time offline';
}

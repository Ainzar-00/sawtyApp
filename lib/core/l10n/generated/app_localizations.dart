import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'SAWTY'**
  String get appName;

  /// No description provided for @appSlogan.
  ///
  /// In fr, this message translates to:
  /// **'Votre voix est entendue'**
  String get appSlogan;

  /// No description provided for @common_cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get common_cancel;

  /// No description provided for @common_confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get common_confirm;

  /// No description provided for @common_retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get common_retry;

  /// No description provided for @common_save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get common_delete;

  /// No description provided for @common_close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get common_close;

  /// No description provided for @common_loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement...'**
  String get common_loading;

  /// No description provided for @common_error.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get common_error;

  /// No description provided for @common_offline.
  ///
  /// In fr, this message translates to:
  /// **'Aucune connexion Internet'**
  String get common_offline;

  /// No description provided for @common_pullToRefresh.
  ///
  /// In fr, this message translates to:
  /// **'Tirez pour actualiser'**
  String get common_pullToRefresh;

  /// No description provided for @common_seeAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get common_seeAll;

  /// No description provided for @common_search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher...'**
  String get common_search;

  /// No description provided for @common_filter.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get common_filter;

  /// No description provided for @common_all.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get common_all;

  /// No description provided for @common_active.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get common_active;

  /// No description provided for @common_closed.
  ///
  /// In fr, this message translates to:
  /// **'Clôturé'**
  String get common_closed;

  /// No description provided for @common_draft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get common_draft;

  /// No description provided for @nav_home.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get nav_home;

  /// No description provided for @nav_polls.
  ///
  /// In fr, this message translates to:
  /// **'Sondages'**
  String get nav_polls;

  /// No description provided for @nav_petitions.
  ///
  /// In fr, this message translates to:
  /// **'Pétitions'**
  String get nav_petitions;

  /// No description provided for @nav_groups.
  ///
  /// In fr, this message translates to:
  /// **'Groupes'**
  String get nav_groups;

  /// No description provided for @nav_notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get nav_notifications;

  /// No description provided for @nav_profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get nav_profile;

  /// No description provided for @auth_login.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get auth_login;

  /// No description provided for @auth_register.
  ///
  /// In fr, this message translates to:
  /// **'Inscription'**
  String get auth_register;

  /// No description provided for @auth_email.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get auth_email;

  /// No description provided for @auth_password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get auth_password;

  /// No description provided for @auth_username.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'utilisateur'**
  String get auth_username;

  /// No description provided for @auth_firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get auth_firstName;

  /// No description provided for @auth_lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get auth_lastName;

  /// No description provided for @auth_loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour faire entendre votre voix'**
  String get auth_loginSubtitle;

  /// No description provided for @auth_registerSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte citoyen SAWTY'**
  String get auth_registerSubtitle;

  /// No description provided for @auth_noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas de compte ? S\'inscrire'**
  String get auth_noAccount;

  /// No description provided for @auth_hasAccount.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà un compte ? Se connecter'**
  String get auth_hasAccount;

  /// No description provided for @auth_logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get auth_logout;

  /// No description provided for @auth_logoutConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Êtes-vous sûr de vouloir vous déconnecter ?'**
  String get auth_logoutConfirm;

  /// No description provided for @auth_accountSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Compte suspendu'**
  String get auth_accountSuspended;

  /// No description provided for @auth_accountSuspendedMsg.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été suspendu par un administrateur. Contactez le support pour plus d\'informations.'**
  String get auth_accountSuspendedMsg;

  /// No description provided for @auth_accountPending.
  ///
  /// In fr, this message translates to:
  /// **'Compte en attente d\'activation'**
  String get auth_accountPending;

  /// No description provided for @auth_accountPendingMsg.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est en attente de validation par un administrateur. Aucune confirmation par e-mail n\'est nécessaire : un administrateur activera votre accès prochainement.'**
  String get auth_accountPendingMsg;

  /// No description provided for @auth_invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get auth_invalidCredentials;

  /// No description provided for @auth_duplicateUser.
  ///
  /// In fr, this message translates to:
  /// **'Cet email ou nom d\'utilisateur est déjà utilisé.'**
  String get auth_duplicateUser;

  /// No description provided for @poll_createTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un sondage'**
  String get poll_createTitle;

  /// No description provided for @poll_editTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le sondage'**
  String get poll_editTitle;

  /// No description provided for @poll_question.
  ///
  /// In fr, this message translates to:
  /// **'Question ou titre'**
  String get poll_question;

  /// No description provided for @poll_description.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultative)'**
  String get poll_description;

  /// No description provided for @poll_options.
  ///
  /// In fr, this message translates to:
  /// **'Options de vote'**
  String get poll_options;

  /// No description provided for @poll_addOption.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une option'**
  String get poll_addOption;

  /// No description provided for @poll_endDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de fin'**
  String get poll_endDate;

  /// No description provided for @poll_vote.
  ///
  /// In fr, this message translates to:
  /// **'Voter'**
  String get poll_vote;

  /// No description provided for @poll_voted.
  ///
  /// In fr, this message translates to:
  /// **'A voté'**
  String get poll_voted;

  /// No description provided for @poll_results.
  ///
  /// In fr, this message translates to:
  /// **'Résultats'**
  String get poll_results;

  /// No description provided for @poll_totalVotes.
  ///
  /// In fr, this message translates to:
  /// **'{count} vote(s)'**
  String poll_totalVotes(int count);

  /// No description provided for @poll_voteSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Votre vote a été enregistré avec succès !'**
  String get poll_voteSuccess;

  /// No description provided for @poll_alreadyVoted.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà voté pour ce sondage.'**
  String get poll_alreadyVoted;

  /// No description provided for @poll_closedNotice.
  ///
  /// In fr, this message translates to:
  /// **'Ce sondage est clôturé.'**
  String get poll_closedNotice;

  /// No description provided for @poll_resultsAfterClosure.
  ///
  /// In fr, this message translates to:
  /// **'Les résultats seront disponibles à la clôture du sondage.'**
  String get poll_resultsAfterClosure;

  /// No description provided for @poll_voteToSeeResults.
  ///
  /// In fr, this message translates to:
  /// **'Votez pour afficher les résultats immédiats.'**
  String get poll_voteToSeeResults;

  /// No description provided for @poll_participants.
  ///
  /// In fr, this message translates to:
  /// **'Participants'**
  String get poll_participants;

  /// No description provided for @poll_participantsHidden.
  ///
  /// In fr, this message translates to:
  /// **'Les participants sont masqués pour ce sondage.'**
  String get poll_participantsHidden;

  /// No description provided for @poll_empty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun sondage trouvé.'**
  String get poll_empty;

  /// No description provided for @poll_publish.
  ///
  /// In fr, this message translates to:
  /// **'Publier le sondage'**
  String get poll_publish;

  /// No description provided for @poll_close.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer le sondage'**
  String get poll_close;

  /// No description provided for @petition_createTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lancer une pétition'**
  String get petition_createTitle;

  /// No description provided for @petition_title.
  ///
  /// In fr, this message translates to:
  /// **'Titre de la pétition'**
  String get petition_title;

  /// No description provided for @petition_description.
  ///
  /// In fr, this message translates to:
  /// **'Description détaillée'**
  String get petition_description;

  /// No description provided for @petition_targetSignatures.
  ///
  /// In fr, this message translates to:
  /// **'Objectif de signatures'**
  String get petition_targetSignatures;

  /// No description provided for @petition_sign.
  ///
  /// In fr, this message translates to:
  /// **'Signer la pétition'**
  String get petition_sign;

  /// No description provided for @petition_signed.
  ///
  /// In fr, this message translates to:
  /// **'Pétition signée'**
  String get petition_signed;

  /// No description provided for @petition_signSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Votre signature a été enregistrée avec succès !'**
  String get petition_signSuccess;

  /// No description provided for @petition_alreadySigned.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà signé cette pétition.'**
  String get petition_alreadySigned;

  /// No description provided for @petition_progress.
  ///
  /// In fr, this message translates to:
  /// **'{current} sur {target} signatures'**
  String petition_progress(int current, int target);

  /// No description provided for @petition_totalSignatures.
  ///
  /// In fr, this message translates to:
  /// **'{count} signature(s)'**
  String petition_totalSignatures(int count);

  /// No description provided for @petition_closedNotice.
  ///
  /// In fr, this message translates to:
  /// **'Cette pétition est clôturée.'**
  String get petition_closedNotice;

  /// No description provided for @petition_empty.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pétition trouvée.'**
  String get petition_empty;

  /// No description provided for @petition_publish.
  ///
  /// In fr, this message translates to:
  /// **'Publier la pétition'**
  String get petition_publish;

  /// No description provided for @petition_close.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer la pétition'**
  String get petition_close;

  /// No description provided for @profile_settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get profile_settings;

  /// No description provided for @profile_language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get profile_language;

  /// No description provided for @profile_french.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get profile_french;

  /// No description provided for @profile_arabic.
  ///
  /// In fr, this message translates to:
  /// **'العربية (Arabe)'**
  String get profile_arabic;

  /// No description provided for @profile_english.
  ///
  /// In fr, this message translates to:
  /// **'English (Anglais)'**
  String get profile_english;

  /// No description provided for @profile_myActivity.
  ///
  /// In fr, this message translates to:
  /// **'Mon activité'**
  String get profile_myActivity;

  /// No description provided for @profile_myPolls.
  ///
  /// In fr, this message translates to:
  /// **'Mes sondages'**
  String get profile_myPolls;

  /// No description provided for @profile_myPetitions.
  ///
  /// In fr, this message translates to:
  /// **'Mes pétitions'**
  String get profile_myPetitions;

  /// No description provided for @profile_myGroups.
  ///
  /// In fr, this message translates to:
  /// **'Mes groupes'**
  String get profile_myGroups;

  /// No description provided for @realtime_connected.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel actif'**
  String get realtime_connected;

  /// No description provided for @realtime_reconnecting.
  ///
  /// In fr, this message translates to:
  /// **'Reconnexion en temps réel...'**
  String get realtime_reconnecting;

  /// No description provided for @realtime_disconnected.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel hors ligne'**
  String get realtime_disconnected;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}

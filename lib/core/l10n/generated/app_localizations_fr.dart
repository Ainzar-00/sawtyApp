// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'SAWTY';

  @override
  String get appSlogan => 'Votre voix est entendue';

  @override
  String get common_cancel => 'Annuler';

  @override
  String get common_confirm => 'Confirmer';

  @override
  String get common_retry => 'Réessayer';

  @override
  String get common_save => 'Enregistrer';

  @override
  String get common_delete => 'Supprimer';

  @override
  String get common_close => 'Fermer';

  @override
  String get common_loading => 'Chargement...';

  @override
  String get common_error => 'Une erreur est survenue';

  @override
  String get common_offline => 'Aucune connexion Internet';

  @override
  String get common_pullToRefresh => 'Tirez pour actualiser';

  @override
  String get common_seeAll => 'Voir tout';

  @override
  String get common_search => 'Rechercher...';

  @override
  String get common_filter => 'Filtrer';

  @override
  String get common_all => 'Tous';

  @override
  String get common_active => 'Actif';

  @override
  String get common_closed => 'Clôturé';

  @override
  String get common_draft => 'Brouillon';

  @override
  String get nav_home => 'Accueil';

  @override
  String get nav_polls => 'Sondages';

  @override
  String get nav_petitions => 'Pétitions';

  @override
  String get nav_groups => 'Groupes';

  @override
  String get nav_notifications => 'Notifications';

  @override
  String get nav_profile => 'Profil';

  @override
  String get auth_login => 'Connexion';

  @override
  String get auth_register => 'Inscription';

  @override
  String get auth_email => 'Adresse e-mail';

  @override
  String get auth_password => 'Mot de passe';

  @override
  String get auth_username => 'Nom d\'utilisateur';

  @override
  String get auth_firstName => 'Prénom';

  @override
  String get auth_lastName => 'Nom';

  @override
  String get auth_loginSubtitle =>
      'Connectez-vous pour faire entendre votre voix';

  @override
  String get auth_registerSubtitle => 'Créez votre compte citoyen SAWTY';

  @override
  String get auth_noAccount => 'Vous n\'avez pas de compte ? S\'inscrire';

  @override
  String get auth_hasAccount => 'Vous avez déjà un compte ? Se connecter';

  @override
  String get auth_logout => 'Déconnexion';

  @override
  String get auth_logoutConfirm =>
      'Êtes-vous sûr de vouloir vous déconnecter ?';

  @override
  String get auth_accountSuspended => 'Compte suspendu';

  @override
  String get auth_accountSuspendedMsg =>
      'Votre compte a été suspendu par un administrateur. Contactez le support pour plus d\'informations.';

  @override
  String get auth_accountPending => 'Compte en attente d\'activation';

  @override
  String get auth_accountPendingMsg =>
      'Votre compte est en attente de validation par un administrateur. Aucune confirmation par e-mail n\'est nécessaire : un administrateur activera votre accès prochainement.';

  @override
  String get auth_invalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get auth_duplicateUser =>
      'Cet email ou nom d\'utilisateur est déjà utilisé.';

  @override
  String get poll_createTitle => 'Créer un sondage';

  @override
  String get poll_editTitle => 'Modifier le sondage';

  @override
  String get poll_question => 'Question ou titre';

  @override
  String get poll_description => 'Description (facultative)';

  @override
  String get poll_options => 'Options de vote';

  @override
  String get poll_addOption => 'Ajouter une option';

  @override
  String get poll_endDate => 'Date de fin';

  @override
  String get poll_vote => 'Voter';

  @override
  String get poll_voted => 'A voté';

  @override
  String get poll_results => 'Résultats';

  @override
  String poll_totalVotes(int count) {
    return '$count vote(s)';
  }

  @override
  String get poll_voteSuccess => 'Votre vote a été enregistré avec succès !';

  @override
  String get poll_alreadyVoted => 'Vous avez déjà voté pour ce sondage.';

  @override
  String get poll_closedNotice => 'Ce sondage est clôturé.';

  @override
  String get poll_resultsAfterClosure =>
      'Les résultats seront disponibles à la clôture du sondage.';

  @override
  String get poll_voteToSeeResults =>
      'Votez pour afficher les résultats immédiats.';

  @override
  String get poll_participants => 'Participants';

  @override
  String get poll_participantsHidden =>
      'Les participants sont masqués pour ce sondage.';

  @override
  String get poll_empty => 'Aucun sondage trouvé.';

  @override
  String get poll_publish => 'Publier le sondage';

  @override
  String get poll_close => 'Clôturer le sondage';

  @override
  String get petition_createTitle => 'Lancer une pétition';

  @override
  String get petition_title => 'Titre de la pétition';

  @override
  String get petition_description => 'Description détaillée';

  @override
  String get petition_targetSignatures => 'Objectif de signatures';

  @override
  String get petition_sign => 'Signer la pétition';

  @override
  String get petition_signed => 'Pétition signée';

  @override
  String get petition_signSuccess =>
      'Votre signature a été enregistrée avec succès !';

  @override
  String get petition_alreadySigned => 'Vous avez déjà signé cette pétition.';

  @override
  String petition_progress(int current, int target) {
    return '$current sur $target signatures';
  }

  @override
  String petition_totalSignatures(int count) {
    return '$count signature(s)';
  }

  @override
  String get petition_closedNotice => 'Cette pétition est clôturée.';

  @override
  String get petition_empty => 'Aucune pétition trouvée.';

  @override
  String get petition_publish => 'Publier la pétition';

  @override
  String get petition_close => 'Clôturer la pétition';

  @override
  String get profile_settings => 'Paramètres';

  @override
  String get profile_language => 'Langue';

  @override
  String get profile_french => 'Français';

  @override
  String get profile_arabic => 'العربية (Arabe)';

  @override
  String get profile_english => 'English (Anglais)';

  @override
  String get profile_myActivity => 'Mon activité';

  @override
  String get profile_myPolls => 'Mes sondages';

  @override
  String get profile_myPetitions => 'Mes pétitions';

  @override
  String get profile_myGroups => 'Mes groupes';

  @override
  String get realtime_connected => 'Temps réel actif';

  @override
  String get realtime_reconnecting => 'Reconnexion en temps réel...';

  @override
  String get realtime_disconnected => 'Temps réel hors ligne';
}

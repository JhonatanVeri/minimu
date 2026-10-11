// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get prefsOpen => 'Langue et thème';

  @override
  String get prefsLanguage => 'Langue';

  @override
  String get prefsTheme => 'Thème';

  @override
  String get prefsLight => 'Clair';

  @override
  String get prefsDark => 'Sombre';

  @override
  String get prefsSystem => 'Système';

  @override
  String get prefsSaveError =>
      'Votre préférence n\'a pas pu être enregistrée. Elle n\'a été appliquée que sur cet appareil.';

  @override
  String get authLogoAlt => 'MINIMU';

  @override
  String get authImageAlt => 'Illustration MINIMU';

  @override
  String get authTagline => 'Plateforme académique institutionnelle';

  @override
  String get authBackToLogin => 'Retour à la connexion';

  @override
  String get authFieldsEmail => 'Adresse e-mail';

  @override
  String get authFieldsEmailPlaceholder => 'vous@ecole.edu';

  @override
  String get authFieldsPassword => 'Mot de passe';

  @override
  String get authFieldsPasswordPlaceholder => 'Votre mot de passe';

  @override
  String get authFieldsShowPassword => 'Afficher le mot de passe';

  @override
  String get authFieldsHidePassword => 'Masquer le mot de passe';

  @override
  String get authLoginCaption =>
      'Toute la gestion académique de votre école, au même endroit.';

  @override
  String get authLoginHeading => 'Content de vous revoir';

  @override
  String get authLoginSubheading =>
      'Connectez-vous avec votre compte institutionnel';

  @override
  String get authLoginSubmit => 'Se connecter';

  @override
  String get authLoginSubmitting => 'Connexion…';

  @override
  String get authLoginForgot => 'Mot de passe oublié ?';

  @override
  String get authLoginNewSchool => 'Votre école n\'utilise pas encore MINIMU ?';

  @override
  String get authLoginRegister => 'Demander l\'accès';

  @override
  String get authLoginFeatureMulti => 'Multi-établissements';

  @override
  String get authLoginFeatureAcademic => 'Gestion académique';

  @override
  String get authLoginFeatureSecure => 'Accès sécurisé';

  @override
  String get authOtpHeading => 'Vérification en deux étapes';

  @override
  String get authOtpHint => 'Nous avons envoyé un code à 6 chiffres à';

  @override
  String get authOtpYourEmail => 'votre e-mail';

  @override
  String authOtpBoxLabel(int n, int total) {
    return 'Chiffre $n sur $total';
  }

  @override
  String get authOtpVerify => 'Vérifier';

  @override
  String get authOtpVerifying => 'Vérification…';

  @override
  String get authOtpRemaining => 'Temps restant';

  @override
  String get authOtpExpiring => 'Le code va expirer !';

  @override
  String get authOtpExpired => 'Le code a expiré. Demandez-en un nouveau.';

  @override
  String get authOtpResend => 'Renvoyer le code';

  @override
  String authOtpResendIn(String time) {
    return 'Renvoyer dans $time';
  }

  @override
  String get authOtpResending => 'Envoi…';

  @override
  String get authOtpResent => 'Nous vous avons envoyé un nouveau code.';

  @override
  String get authOtpPaste => 'Vous pouvez coller le code complet.';

  @override
  String get authResetCaption =>
      'Retrouvez l\'accès à votre compte en toute sécurité.';

  @override
  String get authResetRequestHeading => 'Réinitialiser le mot de passe';

  @override
  String get authResetRequestIntro =>
      'Saisissez votre e-mail et nous vous enverrons un lien pour créer un nouveau mot de passe.';

  @override
  String get authResetSend => 'Envoyer le lien';

  @override
  String get authResetSending => 'Envoi…';

  @override
  String get authResetSentHeading => 'Consultez votre boîte de réception';

  @override
  String get authResetSentBody =>
      'Si l\'e-mail est enregistré, vous recevrez un lien pour réinitialiser votre mot de passe. Vérifiez aussi vos courriers indésirables.';

  @override
  String get authResetNewHeading => 'Créez votre nouveau mot de passe';

  @override
  String get authResetNewIntro =>
      'Choisissez un mot de passe robuste que vous n\'utilisez nulle part ailleurs.';

  @override
  String get authResetNewPassword => 'Nouveau mot de passe';

  @override
  String get authResetConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get authResetChange => 'Changer le mot de passe';

  @override
  String get authResetChanging => 'Enregistrement…';

  @override
  String get authResetRuleMin => 'Au moins 8 caractères';

  @override
  String get authResetRuleMix => 'Lettres et chiffres';

  @override
  String get authResetRuleMatch => 'Les mots de passe correspondent';

  @override
  String get authResetStrength => 'Robustesse';

  @override
  String get authResetStrength0 => 'Très faible';

  @override
  String get authResetStrength1 => 'Faible';

  @override
  String get authResetStrength2 => 'Correcte';

  @override
  String get authResetStrength3 => 'Bonne';

  @override
  String get authResetStrength4 => 'Excellente';

  @override
  String get authResetSuccessHeading => 'C\'est fait !';

  @override
  String get authResetSuccessBody =>
      'Votre mot de passe a bien été mis à jour. Nous vous redirigeons vers la connexion dans quelques secondes.';

  @override
  String get authResetGoLogin => 'Aller à la connexion';

  @override
  String get authErrorsGeneric =>
      'Une erreur inattendue s\'est produite. Veuillez réessayer.';

  @override
  String get authErrorsNetwork =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';

  @override
  String get authErrorsInvalidCredentials =>
      'E-mail ou mot de passe incorrect.';

  @override
  String authErrorsAttemptsLeft(int count) {
    return 'E-mail ou mot de passe incorrect. Il vous reste $count tentatives avant le blocage de votre compte.';
  }

  @override
  String get authErrorsAttemptsLeftOne =>
      'E-mail ou mot de passe incorrect. Il vous reste 1 tentative avant le blocage de votre compte.';

  @override
  String authErrorsLocked(int minutes) {
    return 'Votre compte est bloqué pendant $minutes minutes en raison de trop nombreuses tentatives échouées.';
  }

  @override
  String authErrorsLockedUntil(String time) {
    return 'Votre compte est temporairement bloqué. Vous pourrez réessayer dans $time.';
  }

  @override
  String get authErrorsLockedTitle => 'Compte temporairement bloqué';

  @override
  String get authErrorsInactive =>
      'Votre compte est inactif. Contactez l\'administrateur de votre établissement.';

  @override
  String get authErrorsInvalidOtp => 'Le code est incorrect ou a expiré.';

  @override
  String get authErrorsEmailRequired => 'Saisissez votre adresse e-mail.';

  @override
  String get authErrorsEmailInvalid =>
      'Saisissez un e-mail valide, par exemple nom@ecole.edu.';

  @override
  String get authErrorsPasswordRequired => 'Saisissez votre mot de passe.';

  @override
  String get authErrorsPasswordMin =>
      'Le mot de passe doit contenir au moins 8 caractères.';

  @override
  String get authErrorsPasswordsMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get authErrorsResetSend =>
      'Nous n\'avons pas pu envoyer l\'e-mail. Réessayez plus tard.';

  @override
  String get authErrorsResetInvalid =>
      'Le lien est invalide ou a expiré. Demandez-en un nouveau.';

  @override
  String get authErrorsResendFailed =>
      'Nous n\'avons pas pu renvoyer le code. Veuillez réessayer.';

  @override
  String get navDashboard => 'Tableau de bord';

  @override
  String get navStudents => 'Élèves';

  @override
  String get navTeachers => 'Enseignants';

  @override
  String get navAcademic => 'Académique';

  @override
  String get navGrades => 'Notes';

  @override
  String get navChat => 'Chat';

  @override
  String get navCalendar => 'Calendrier';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get navAnalytics => 'Analytique';

  @override
  String get navCourses => 'Mes cours';

  @override
  String get navActivities => 'Activités';

  @override
  String get navGradebook => 'Évaluations';

  @override
  String get navMyGrades => 'Mes notes';

  @override
  String get navInstitutions => 'Établissements';

  @override
  String get navRequests => 'Demandes';

  @override
  String get navUsers => 'Utilisateurs';

  @override
  String get navStaff => 'Personnel';

  @override
  String get navHome => 'Accueil';

  @override
  String get navProfile => 'Profil';

  @override
  String get navForum => 'Forum';

  @override
  String get navSupport => 'Assistance';

  @override
  String get navMore => 'Plus';

  @override
  String get rolesSUPERADMIN => 'Super administrateur';

  @override
  String get rolesRECTOR => 'Directeur';

  @override
  String get rolesADMIN => 'Administrateur';

  @override
  String get rolesDIRECTOR => 'Directeur pédagogique';

  @override
  String get rolesTEACHER => 'Enseignant';

  @override
  String get rolesSTUDENT => 'Élève';

  @override
  String get rolesPARENT => 'Parent / Tuteur';

  @override
  String get shellSkipToContent => 'Aller au contenu';

  @override
  String get shellMenuLabel => 'Menu principal';

  @override
  String get shellOpenMenu => 'Ouvrir le menu';

  @override
  String get shellCloseMenu => 'Fermer le menu';

  @override
  String get shellCollapse => 'Réduire le menu latéral';

  @override
  String get shellExpand => 'Développer le menu latéral';

  @override
  String get shellBreadcrumbs => 'Fil d\'Ariane';

  @override
  String get shellNotifications => 'Notifications';

  @override
  String get shellNotificationsEmpty => 'Vous n\'avez aucune notification';

  @override
  String get shellNotificationsError =>
      'Impossible de charger les notifications.';

  @override
  String shellNotificationsNew(int count) {
    return '$count nouvelles';
  }

  @override
  String get shellNotificationUSER_CREATED => 'Votre compte a été créé';

  @override
  String get shellNotificationCREDENTIALS_SENT =>
      'Nous vous avons envoyé vos identifiants';

  @override
  String get shellNotificationGRADE_PUBLISHED => 'Une note a été publiée';

  @override
  String get shellNotificationOther => 'Nouvelle notification';

  @override
  String get shellUserMenu => 'Menu utilisateur';

  @override
  String get shellLogout => 'Se déconnecter';

  @override
  String get shellDefaultInstitution => 'Mon établissement';

  @override
  String get shellParentNoChildren => 'Aucun enfant associé';

  @override
  String get shellParentContact => 'Contactez le directeur';

  @override
  String get shellParentNoGrade => 'Sans niveau';

  @override
  String get shellParentPick => 'Choisir un enfant';

  @override
  String get shellParentBlockedTitle => 'Accès non disponible';

  @override
  String get shellParentBlockedBody =>
      'Le module parents n\'est pas activé pour cet établissement. Contactez le directeur si vous pensez qu\'il s\'agit d\'une erreur.';

  @override
  String get shellLogoutConfirm => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get shellMoreSections => 'Autres sections';
}

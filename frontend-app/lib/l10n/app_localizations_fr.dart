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

  @override
  String get dashboardLoadError => 'Impossible de charger les données.';

  @override
  String get dashboardGoodMorning => 'Bonjour,';

  @override
  String get dashboardGoodAfternoon => 'Bon après-midi,';

  @override
  String get dashboardGoodEvening => 'Bonsoir,';

  @override
  String get dashboardViewAll => 'Tout voir';

  @override
  String get dashboardView => 'Voir';

  @override
  String get dashboardQuickActions => 'Actions rapides';

  @override
  String get dashboardNotices => 'Avis';

  @override
  String get dashboardNoticesEmpty => 'Aucun avis en attente';

  @override
  String get dashboardRectorSubtitle => 'Résumé de votre établissement';

  @override
  String get dashboardRectorStudents => 'Élèves';

  @override
  String get dashboardRectorStudentsHint => 'inscrits';

  @override
  String get dashboardRectorTeachers => 'Enseignants';

  @override
  String get dashboardRectorTeachersHint => 'actifs';

  @override
  String get dashboardRectorSubjects => 'Matières';

  @override
  String get dashboardRectorSubjectsHint => 'enregistrées';

  @override
  String get dashboardRectorGroups => 'Groupes';

  @override
  String get dashboardRectorGroupsHint => 'actifs';

  @override
  String get dashboardRectorActivePeriod => 'Période académique active';

  @override
  String get dashboardRectorInProgress => 'En cours';

  @override
  String get dashboardRectorNoPeriod => 'Aucune période définie';

  @override
  String get dashboardRectorQaEnroll => 'Inscrire un élève';

  @override
  String get dashboardRectorQaTeacher => 'Ajouter un enseignant';

  @override
  String get dashboardRectorQaSubjects => 'Gérer les matières';

  @override
  String get dashboardRectorQaGrades => 'Voir les notes';

  @override
  String get dashboardRectorSummary => 'Résumé de l\'établissement';

  @override
  String get dashboardRectorTotalPeriods => 'Total des périodes';

  @override
  String get dashboardTeacherSubtitle => 'Vos cours et activités';

  @override
  String get dashboardTeacherActiveCourses => 'Cours actifs';

  @override
  String get dashboardTeacherThisPeriod => 'cette période';

  @override
  String get dashboardTeacherTotalCourses => 'Total des cours';

  @override
  String get dashboardTeacherAssigned => 'attribués';

  @override
  String get dashboardTeacherGroups => 'Groupes';

  @override
  String get dashboardTeacherGroupsHint => 'sous votre responsabilité';

  @override
  String get dashboardTeacherMyActive => 'Mes cours actifs';

  @override
  String dashboardTeacherCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cours',
      one: '# cours',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTeacherNoActive =>
      'Vous n\'avez aucun cours actif cette période';

  @override
  String dashboardTeacherGroup(String name) {
    return 'Groupe $name';
  }

  @override
  String get dashboardTeacherQaCourses => 'Voir mes cours';

  @override
  String get dashboardTeacherQaActivity => 'Créer une activité';

  @override
  String get dashboardTeacherQaGrade => 'Saisir une note';

  @override
  String get dashboardTeacherSummary => 'Résumé';

  @override
  String get dashboardStudentSubtitle => 'Votre progression scolaire';

  @override
  String get dashboardStudentAverage => 'Moyenne générale';

  @override
  String get dashboardStudentRecorded => 'Notes enregistrées';

  @override
  String get dashboardStudentGrade => 'Niveau';

  @override
  String get dashboardStudentGroup => 'Groupe';

  @override
  String get dashboardStudentLatest => 'Dernières notes';

  @override
  String get dashboardStudentNoGrades => 'Pas encore de notes';

  @override
  String get dashboardStudentSubjectFallback => 'Matière';

  @override
  String get dashboardStudentInfo => 'Mes informations';

  @override
  String get dashboardStudentDocument => 'Pièce d’identité';

  @override
  String get dashboardStudentEnrolled => 'Inscrit le';

  @override
  String get dashboardStudentInstitution => 'Établissement';

  @override
  String get dashboardStudentCalendar => 'Calendrier académique';

  @override
  String get dashboardStudentCalendarHint =>
      'Consultez les événements et dates importantes';

  @override
  String dashboardParentViewing(String name) {
    return 'Vous consultez $name';
  }

  @override
  String get dashboardAdminSubtitle => 'Panneau d\'administration global';

  @override
  String get dashboardAdminInstitutions => 'Établissements actifs';

  @override
  String dashboardAdminInstitutionsHint(int count, String suspended) {
    return '$count enregistrés · $suspended suspendus';
  }

  @override
  String get dashboardAdminPending => 'Demandes en attente';

  @override
  String get dashboardAdminPendingHint => 'en attente de révision';

  @override
  String get dashboardAdminApproved => 'Demandes approuvées';

  @override
  String dashboardAdminApprovedHint(int count) {
    return '$count rejetées';
  }

  @override
  String get dashboardAdminUsers => 'Utilisateurs au total';

  @override
  String dashboardAdminUsersHint(int count) {
    return '$count actifs';
  }

  @override
  String get dashboardAdminRequestsPanel => 'Demandes d\'accès';

  @override
  String get dashboardAdminRejected => 'Rejetées';

  @override
  String get dashboardAdminUsersByRole => 'Utilisateurs par rôle';

  @override
  String get dashboardAdminOthers => 'Autres';

  @override
  String get dashboardAdminRecentInstitutions => 'Derniers établissements';

  @override
  String get dashboardAdminNoInstitutions => 'Pas encore d\'établissements';

  @override
  String get dashboardAdminStatusActive => 'Active';

  @override
  String get dashboardAdminStatusSuspended => 'Suspendue';

  @override
  String get dashboardAdminRecentActivity => 'Activité récente';

  @override
  String get dashboardAdminNoActivity => 'Aucune activité récente';

  @override
  String get dashboardAdminDelivered => 'Livré';

  @override
  String get dashboardAdminFailed => 'Échec de l\'envoi';

  @override
  String get dashboardAppSummary => 'Résumé';

  @override
  String get dashboardAppMyPerformance => 'Mes résultats';

  @override
  String get dashboardAppMyChildren => 'Mes enfants';

  @override
  String get dashboardAppSystemSummary => 'Résumé du système';

  @override
  String get dashboardAppPeriods => 'Périodes académiques';

  @override
  String get dashboardAppAnalyticsStat => 'Analytique';

  @override
  String get dashboardAppAnalyticsView => 'Voir';

  @override
  String get dashboardAppMyCourses => 'Mes cours';

  @override
  String get dashboardAppStudentsStat => 'Élèves';

  @override
  String get dashboardAppPendingActivities => 'Activités à rendre';

  @override
  String get dashboardAppInstitutionsStat => 'Établissements';

  @override
  String get dashboardAppPendingRequests => 'Demandes en attente';

  @override
  String get dashboardAppRegisteredUsers => 'Utilisateurs enregistrés';

  @override
  String get dashboardAppContactAdmin =>
      'Contactez l\'administrateur pour associer le compte de votre enfant';

  @override
  String get dashboardAppRStaff => 'Personnel enseignant';

  @override
  String get dashboardAppRStaffSub => 'Gérer enseignants et administratifs';

  @override
  String get dashboardAppRAcademic => 'Gestion académique';

  @override
  String get dashboardAppRAcademicSub => 'Périodes, niveaux et cours';

  @override
  String get dashboardAppRGrades => 'Notes';

  @override
  String get dashboardAppRGradesSub => 'Consulter notes et résultats';

  @override
  String get dashboardAppRAnalytics => 'Analytique institutionnelle';

  @override
  String get dashboardAppRAnalyticsSub =>
      'Statistiques et rapports de performance';

  @override
  String get dashboardAppRCalendar => 'Calendrier institutionnel';

  @override
  String get dashboardAppRCalendarSub => 'Événements et dates importantes';

  @override
  String get dashboardAppTCourses => 'Mes cours';

  @override
  String get dashboardAppTCoursesSub => 'Voir et gérer vos groupes';

  @override
  String get dashboardAppTActivities => 'Activités';

  @override
  String get dashboardAppTActivitiesSub => 'Devoirs, forums et évaluations';

  @override
  String get dashboardAppTGrades => 'Évaluations';

  @override
  String get dashboardAppTGradesSub => 'Saisir et consulter les notes';

  @override
  String get dashboardAppTForum => 'Forum';

  @override
  String get dashboardAppTForumSub => 'Discussion avec les élèves';

  @override
  String get dashboardAppTCalendar => 'Calendrier';

  @override
  String get dashboardAppTCalendarSub => 'Événements et dates académiques';

  @override
  String get dashboardAppEGrades => 'Mes notes';

  @override
  String get dashboardAppEGradesSub => 'Voir les notes par matière';

  @override
  String get dashboardAppEActivities => 'Activités';

  @override
  String get dashboardAppEActivitiesSub => 'Devoirs et rendus en attente';

  @override
  String get dashboardAppEForum => 'Forum';

  @override
  String get dashboardAppEForumSub => 'Discussions des cours';

  @override
  String get dashboardAppECalendar => 'Calendrier';

  @override
  String get dashboardAppECalendarSub => 'Événements et dates académiques';

  @override
  String get dashboardAppPGrades => 'Voir les notes';

  @override
  String get dashboardAppPGradesSub => 'Notes et résultats de vos enfants';

  @override
  String get dashboardAppPActivities => 'Activités';

  @override
  String get dashboardAppPActivitiesSub =>
      'Devoirs et évaluations de vos enfants';

  @override
  String get dashboardAppPCalendar => 'Calendrier scolaire';

  @override
  String get dashboardAppPCalendarSub => 'Événements, évaluations et dates';

  @override
  String get dashboardAppPChat => 'Chat';

  @override
  String get dashboardAppPChatSub => 'Communication avec les enseignants';

  @override
  String get dashboardAppSInstitutions => 'Établissements';

  @override
  String get dashboardAppSInstitutionsSub =>
      'Gérer tous les établissements enregistrés';

  @override
  String get dashboardAppSRequests => 'Demandes';

  @override
  String get dashboardAppSRequestsSub =>
      'Approuver ou rejeter les demandes de nouveaux établissements';

  @override
  String get dashboardAppSUsers => 'Utilisateurs';

  @override
  String get dashboardAppSUsersSub => 'Voir et créer des comptes utilisateur';

  @override
  String get dashboardAppSSettings => 'Paramètres';

  @override
  String get dashboardAppSSettingsSub => 'Paramètres du système et du profil';
}

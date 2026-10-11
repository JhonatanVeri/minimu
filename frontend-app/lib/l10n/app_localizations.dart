import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// No description provided for @commonSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get commonClose;

  /// No description provided for @commonLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get commonLoading;

  /// No description provided for @commonRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get commonRetry;

  /// No description provided for @prefsOpen.
  ///
  /// In es, this message translates to:
  /// **'Idioma y tema'**
  String get prefsOpen;

  /// No description provided for @prefsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get prefsLanguage;

  /// No description provided for @prefsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get prefsTheme;

  /// No description provided for @prefsLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get prefsLight;

  /// No description provided for @prefsDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get prefsDark;

  /// No description provided for @prefsSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get prefsSystem;

  /// No description provided for @prefsSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar tu preferencia. Se aplicó solo en este dispositivo.'**
  String get prefsSaveError;

  /// No description provided for @authLogoAlt.
  ///
  /// In es, this message translates to:
  /// **'MINIMU'**
  String get authLogoAlt;

  /// No description provided for @authImageAlt.
  ///
  /// In es, this message translates to:
  /// **'Ilustración de MINIMU'**
  String get authImageAlt;

  /// No description provided for @authTagline.
  ///
  /// In es, this message translates to:
  /// **'Plataforma académica institucional'**
  String get authTagline;

  /// No description provided for @authBackToLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver al inicio de sesión'**
  String get authBackToLogin;

  /// No description provided for @authFieldsEmail.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get authFieldsEmail;

  /// No description provided for @authFieldsEmailPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'tu@colegio.edu.co'**
  String get authFieldsEmailPlaceholder;

  /// No description provided for @authFieldsPassword.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get authFieldsPassword;

  /// No description provided for @authFieldsPasswordPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña'**
  String get authFieldsPasswordPlaceholder;

  /// No description provided for @authFieldsShowPassword.
  ///
  /// In es, this message translates to:
  /// **'Mostrar contraseña'**
  String get authFieldsShowPassword;

  /// No description provided for @authFieldsHidePassword.
  ///
  /// In es, this message translates to:
  /// **'Ocultar contraseña'**
  String get authFieldsHidePassword;

  /// No description provided for @authLoginCaption.
  ///
  /// In es, this message translates to:
  /// **'Toda la gestión académica de tu colegio, en un solo lugar.'**
  String get authLoginCaption;

  /// No description provided for @authLoginHeading.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido de nuevo'**
  String get authLoginHeading;

  /// No description provided for @authLoginSubheading.
  ///
  /// In es, this message translates to:
  /// **'Ingresa con tu cuenta institucional'**
  String get authLoginSubheading;

  /// No description provided for @authLoginSubmit.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get authLoginSubmit;

  /// No description provided for @authLoginSubmitting.
  ///
  /// In es, this message translates to:
  /// **'Ingresando…'**
  String get authLoginSubmitting;

  /// No description provided for @authLoginForgot.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get authLoginForgot;

  /// No description provided for @authLoginNewSchool.
  ///
  /// In es, this message translates to:
  /// **'¿Tu colegio aún no usa MINIMU?'**
  String get authLoginNewSchool;

  /// No description provided for @authLoginRegister.
  ///
  /// In es, this message translates to:
  /// **'Solicita acceso'**
  String get authLoginRegister;

  /// No description provided for @authLoginFeatureMulti.
  ///
  /// In es, this message translates to:
  /// **'Multi-institución'**
  String get authLoginFeatureMulti;

  /// No description provided for @authLoginFeatureAcademic.
  ///
  /// In es, this message translates to:
  /// **'Gestión académica'**
  String get authLoginFeatureAcademic;

  /// No description provided for @authLoginFeatureSecure.
  ///
  /// In es, this message translates to:
  /// **'Acceso seguro'**
  String get authLoginFeatureSecure;

  /// No description provided for @authOtpHeading.
  ///
  /// In es, this message translates to:
  /// **'Verificación en dos pasos'**
  String get authOtpHeading;

  /// No description provided for @authOtpHint.
  ///
  /// In es, this message translates to:
  /// **'Enviamos un código de 6 dígitos a'**
  String get authOtpHint;

  /// No description provided for @authOtpYourEmail.
  ///
  /// In es, this message translates to:
  /// **'tu correo'**
  String get authOtpYourEmail;

  /// No description provided for @authOtpBoxLabel.
  ///
  /// In es, this message translates to:
  /// **'Dígito {n} de {total}'**
  String authOtpBoxLabel(int n, int total);

  /// No description provided for @authOtpVerify.
  ///
  /// In es, this message translates to:
  /// **'Verificar'**
  String get authOtpVerify;

  /// No description provided for @authOtpVerifying.
  ///
  /// In es, this message translates to:
  /// **'Verificando…'**
  String get authOtpVerifying;

  /// No description provided for @authOtpRemaining.
  ///
  /// In es, this message translates to:
  /// **'Tiempo restante'**
  String get authOtpRemaining;

  /// No description provided for @authOtpExpiring.
  ///
  /// In es, this message translates to:
  /// **'¡Código por expirar!'**
  String get authOtpExpiring;

  /// No description provided for @authOtpExpired.
  ///
  /// In es, this message translates to:
  /// **'El código expiró. Solicita uno nuevo.'**
  String get authOtpExpired;

  /// No description provided for @authOtpResend.
  ///
  /// In es, this message translates to:
  /// **'Reenviar código'**
  String get authOtpResend;

  /// No description provided for @authOtpResendIn.
  ///
  /// In es, this message translates to:
  /// **'Reenviar en {time}'**
  String authOtpResendIn(String time);

  /// No description provided for @authOtpResending.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get authOtpResending;

  /// No description provided for @authOtpResent.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un nuevo código.'**
  String get authOtpResent;

  /// No description provided for @authOtpPaste.
  ///
  /// In es, this message translates to:
  /// **'Puedes pegar el código completo.'**
  String get authOtpPaste;

  /// No description provided for @authResetCaption.
  ///
  /// In es, this message translates to:
  /// **'Recupera el acceso a tu cuenta de forma segura.'**
  String get authResetCaption;

  /// No description provided for @authResetRequestHeading.
  ///
  /// In es, this message translates to:
  /// **'Restablecer contraseña'**
  String get authResetRequestHeading;

  /// No description provided for @authResetRequestIntro.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo y te enviaremos un enlace para crear una nueva contraseña.'**
  String get authResetRequestIntro;

  /// No description provided for @authResetSend.
  ///
  /// In es, this message translates to:
  /// **'Enviar enlace'**
  String get authResetSend;

  /// No description provided for @authResetSending.
  ///
  /// In es, this message translates to:
  /// **'Enviando…'**
  String get authResetSending;

  /// No description provided for @authResetSentHeading.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu bandeja'**
  String get authResetSentHeading;

  /// No description provided for @authResetSentBody.
  ///
  /// In es, this message translates to:
  /// **'Si el correo está registrado, recibirás un enlace para restablecer tu contraseña. Revisa también la carpeta de spam.'**
  String get authResetSentBody;

  /// No description provided for @authResetNewHeading.
  ///
  /// In es, this message translates to:
  /// **'Crea tu nueva contraseña'**
  String get authResetNewHeading;

  /// No description provided for @authResetNewIntro.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña segura que no uses en otros sitios.'**
  String get authResetNewIntro;

  /// No description provided for @authResetNewPassword.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get authResetNewPassword;

  /// No description provided for @authResetConfirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get authResetConfirmPassword;

  /// No description provided for @authResetChange.
  ///
  /// In es, this message translates to:
  /// **'Cambiar contraseña'**
  String get authResetChange;

  /// No description provided for @authResetChanging.
  ///
  /// In es, this message translates to:
  /// **'Guardando…'**
  String get authResetChanging;

  /// No description provided for @authResetRuleMin.
  ///
  /// In es, this message translates to:
  /// **'Al menos 8 caracteres'**
  String get authResetRuleMin;

  /// No description provided for @authResetRuleMix.
  ///
  /// In es, this message translates to:
  /// **'Letras y números'**
  String get authResetRuleMix;

  /// No description provided for @authResetRuleMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas coinciden'**
  String get authResetRuleMatch;

  /// No description provided for @authResetStrength.
  ///
  /// In es, this message translates to:
  /// **'Seguridad'**
  String get authResetStrength;

  /// No description provided for @authResetStrength0.
  ///
  /// In es, this message translates to:
  /// **'Muy débil'**
  String get authResetStrength0;

  /// No description provided for @authResetStrength1.
  ///
  /// In es, this message translates to:
  /// **'Débil'**
  String get authResetStrength1;

  /// No description provided for @authResetStrength2.
  ///
  /// In es, this message translates to:
  /// **'Aceptable'**
  String get authResetStrength2;

  /// No description provided for @authResetStrength3.
  ///
  /// In es, this message translates to:
  /// **'Buena'**
  String get authResetStrength3;

  /// No description provided for @authResetStrength4.
  ///
  /// In es, this message translates to:
  /// **'Excelente'**
  String get authResetStrength4;

  /// No description provided for @authResetSuccessHeading.
  ///
  /// In es, this message translates to:
  /// **'¡Listo!'**
  String get authResetSuccessHeading;

  /// No description provided for @authResetSuccessBody.
  ///
  /// In es, this message translates to:
  /// **'Tu contraseña fue actualizada correctamente. Te llevamos al inicio de sesión en unos segundos.'**
  String get authResetSuccessBody;

  /// No description provided for @authResetGoLogin.
  ///
  /// In es, this message translates to:
  /// **'Ir al inicio de sesión'**
  String get authResetGoLogin;

  /// No description provided for @authErrorsGeneric.
  ///
  /// In es, this message translates to:
  /// **'Ocurrió un error inesperado. Inténtalo de nuevo.'**
  String get authErrorsGeneric;

  /// No description provided for @authErrorsNetwork.
  ///
  /// In es, this message translates to:
  /// **'No pudimos conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.'**
  String get authErrorsNetwork;

  /// No description provided for @authErrorsInvalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos.'**
  String get authErrorsInvalidCredentials;

  /// No description provided for @authErrorsAttemptsLeft.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos. Te quedan {count} intentos antes de bloquear tu cuenta.'**
  String authErrorsAttemptsLeft(int count);

  /// No description provided for @authErrorsAttemptsLeftOne.
  ///
  /// In es, this message translates to:
  /// **'Correo o contraseña incorrectos. Te queda 1 intento antes de bloquear tu cuenta.'**
  String get authErrorsAttemptsLeftOne;

  /// No description provided for @authErrorsLocked.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está bloqueada por {minutes} minutos por demasiados intentos fallidos.'**
  String authErrorsLocked(int minutes);

  /// No description provided for @authErrorsLockedUntil.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está bloqueada temporalmente. Podrás volver a intentarlo en {time}.'**
  String authErrorsLockedUntil(String time);

  /// No description provided for @authErrorsLockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuenta bloqueada temporalmente'**
  String get authErrorsLockedTitle;

  /// No description provided for @authErrorsInactive.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está inactiva. Contacta al administrador de tu institución.'**
  String get authErrorsInactive;

  /// No description provided for @authErrorsInvalidOtp.
  ///
  /// In es, this message translates to:
  /// **'El código es incorrecto o ya expiró.'**
  String get authErrorsInvalidOtp;

  /// No description provided for @authErrorsEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu correo electrónico.'**
  String get authErrorsEmailRequired;

  /// No description provided for @authErrorsEmailInvalid.
  ///
  /// In es, this message translates to:
  /// **'Escribe un correo válido, por ejemplo nombre@colegio.edu.co.'**
  String get authErrorsEmailInvalid;

  /// No description provided for @authErrorsPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe tu contraseña.'**
  String get authErrorsPasswordRequired;

  /// No description provided for @authErrorsPasswordMin.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 8 caracteres.'**
  String get authErrorsPasswordMin;

  /// No description provided for @authErrorsPasswordsMismatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden.'**
  String get authErrorsPasswordsMismatch;

  /// No description provided for @authErrorsResetSend.
  ///
  /// In es, this message translates to:
  /// **'No pudimos enviar el correo. Inténtalo de nuevo más tarde.'**
  String get authErrorsResetSend;

  /// No description provided for @authErrorsResetInvalid.
  ///
  /// In es, this message translates to:
  /// **'El enlace es inválido o ya expiró. Solicita uno nuevo.'**
  String get authErrorsResetInvalid;

  /// No description provided for @authErrorsResendFailed.
  ///
  /// In es, this message translates to:
  /// **'No pudimos reenviar el código. Inténtalo de nuevo.'**
  String get authErrorsResendFailed;

  /// No description provided for @navDashboard.
  ///
  /// In es, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navStudents.
  ///
  /// In es, this message translates to:
  /// **'Estudiantes'**
  String get navStudents;

  /// No description provided for @navTeachers.
  ///
  /// In es, this message translates to:
  /// **'Docentes'**
  String get navTeachers;

  /// No description provided for @navAcademic.
  ///
  /// In es, this message translates to:
  /// **'Académico'**
  String get navAcademic;

  /// No description provided for @navGrades.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get navGrades;

  /// No description provided for @navChat.
  ///
  /// In es, this message translates to:
  /// **'Chat'**
  String get navChat;

  /// No description provided for @navCalendar.
  ///
  /// In es, this message translates to:
  /// **'Calendario'**
  String get navCalendar;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get navSettings;

  /// No description provided for @navAnalytics.
  ///
  /// In es, this message translates to:
  /// **'Analítica'**
  String get navAnalytics;

  /// No description provided for @navCourses.
  ///
  /// In es, this message translates to:
  /// **'Mis cursos'**
  String get navCourses;

  /// No description provided for @navActivities.
  ///
  /// In es, this message translates to:
  /// **'Actividades'**
  String get navActivities;

  /// No description provided for @navGradebook.
  ///
  /// In es, this message translates to:
  /// **'Calificaciones'**
  String get navGradebook;

  /// No description provided for @navMyGrades.
  ///
  /// In es, this message translates to:
  /// **'Mis notas'**
  String get navMyGrades;

  /// No description provided for @navInstitutions.
  ///
  /// In es, this message translates to:
  /// **'Instituciones'**
  String get navInstitutions;

  /// No description provided for @navRequests.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes'**
  String get navRequests;

  /// No description provided for @navUsers.
  ///
  /// In es, this message translates to:
  /// **'Usuarios'**
  String get navUsers;

  /// No description provided for @navStaff.
  ///
  /// In es, this message translates to:
  /// **'Personal'**
  String get navStaff;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @navForum.
  ///
  /// In es, this message translates to:
  /// **'Foro'**
  String get navForum;

  /// No description provided for @navSupport.
  ///
  /// In es, this message translates to:
  /// **'Soporte'**
  String get navSupport;

  /// No description provided for @navMore.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get navMore;

  /// No description provided for @rolesSUPERADMIN.
  ///
  /// In es, this message translates to:
  /// **'Super administrador'**
  String get rolesSUPERADMIN;

  /// No description provided for @rolesRECTOR.
  ///
  /// In es, this message translates to:
  /// **'Rector'**
  String get rolesRECTOR;

  /// No description provided for @rolesADMIN.
  ///
  /// In es, this message translates to:
  /// **'Administrador'**
  String get rolesADMIN;

  /// No description provided for @rolesDIRECTOR.
  ///
  /// In es, this message translates to:
  /// **'Director académico'**
  String get rolesDIRECTOR;

  /// No description provided for @rolesTEACHER.
  ///
  /// In es, this message translates to:
  /// **'Docente'**
  String get rolesTEACHER;

  /// No description provided for @rolesSTUDENT.
  ///
  /// In es, this message translates to:
  /// **'Estudiante'**
  String get rolesSTUDENT;

  /// No description provided for @rolesPARENT.
  ///
  /// In es, this message translates to:
  /// **'Padre / Acudiente'**
  String get rolesPARENT;

  /// No description provided for @shellSkipToContent.
  ///
  /// In es, this message translates to:
  /// **'Saltar al contenido'**
  String get shellSkipToContent;

  /// No description provided for @shellMenuLabel.
  ///
  /// In es, this message translates to:
  /// **'Menú principal'**
  String get shellMenuLabel;

  /// No description provided for @shellOpenMenu.
  ///
  /// In es, this message translates to:
  /// **'Abrir menú'**
  String get shellOpenMenu;

  /// No description provided for @shellCloseMenu.
  ///
  /// In es, this message translates to:
  /// **'Cerrar menú'**
  String get shellCloseMenu;

  /// No description provided for @shellCollapse.
  ///
  /// In es, this message translates to:
  /// **'Contraer menú lateral'**
  String get shellCollapse;

  /// No description provided for @shellExpand.
  ///
  /// In es, this message translates to:
  /// **'Expandir menú lateral'**
  String get shellExpand;

  /// No description provided for @shellBreadcrumbs.
  ///
  /// In es, this message translates to:
  /// **'Ruta de navegación'**
  String get shellBreadcrumbs;

  /// No description provided for @shellNotifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get shellNotifications;

  /// No description provided for @shellNotificationsEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tienes notificaciones'**
  String get shellNotificationsEmpty;

  /// No description provided for @shellNotificationsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las notificaciones.'**
  String get shellNotificationsError;

  /// No description provided for @shellNotificationsNew.
  ///
  /// In es, this message translates to:
  /// **'{count} nuevas'**
  String shellNotificationsNew(int count);

  /// No description provided for @shellNotificationUSER_CREATED.
  ///
  /// In es, this message translates to:
  /// **'Se creó tu cuenta'**
  String get shellNotificationUSER_CREATED;

  /// No description provided for @shellNotificationCREDENTIALS_SENT.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos tus credenciales'**
  String get shellNotificationCREDENTIALS_SENT;

  /// No description provided for @shellNotificationGRADE_PUBLISHED.
  ///
  /// In es, this message translates to:
  /// **'Se publicó una nota'**
  String get shellNotificationGRADE_PUBLISHED;

  /// No description provided for @shellNotificationOther.
  ///
  /// In es, this message translates to:
  /// **'Nueva notificación'**
  String get shellNotificationOther;

  /// No description provided for @shellUserMenu.
  ///
  /// In es, this message translates to:
  /// **'Menú de usuario'**
  String get shellUserMenu;

  /// No description provided for @shellLogout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get shellLogout;

  /// No description provided for @shellDefaultInstitution.
  ///
  /// In es, this message translates to:
  /// **'Mi institución'**
  String get shellDefaultInstitution;

  /// No description provided for @shellParentNoChildren.
  ///
  /// In es, this message translates to:
  /// **'Sin hijos vinculados'**
  String get shellParentNoChildren;

  /// No description provided for @shellParentContact.
  ///
  /// In es, this message translates to:
  /// **'Contacta al rector'**
  String get shellParentContact;

  /// No description provided for @shellParentNoGrade.
  ///
  /// In es, this message translates to:
  /// **'Sin grado'**
  String get shellParentNoGrade;

  /// No description provided for @shellParentPick.
  ///
  /// In es, this message translates to:
  /// **'Elegir hijo'**
  String get shellParentPick;

  /// No description provided for @shellParentBlockedTitle.
  ///
  /// In es, this message translates to:
  /// **'Acceso no disponible'**
  String get shellParentBlockedTitle;

  /// No description provided for @shellParentBlockedBody.
  ///
  /// In es, this message translates to:
  /// **'El módulo de padres de familia no está habilitado para esta institución. Contacta al rector si crees que esto es un error.'**
  String get shellParentBlockedBody;

  /// No description provided for @shellLogoutConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro de que deseas cerrar sesión?'**
  String get shellLogoutConfirm;

  /// No description provided for @shellMoreSections.
  ///
  /// In es, this message translates to:
  /// **'Más secciones'**
  String get shellMoreSections;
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
      <String>['en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

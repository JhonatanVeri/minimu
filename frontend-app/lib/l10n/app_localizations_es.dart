// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get prefsOpen => 'Idioma y tema';

  @override
  String get prefsLanguage => 'Idioma';

  @override
  String get prefsTheme => 'Tema';

  @override
  String get prefsLight => 'Claro';

  @override
  String get prefsDark => 'Oscuro';

  @override
  String get prefsSystem => 'Sistema';

  @override
  String get prefsSaveError =>
      'No se pudo guardar tu preferencia. Se aplicó solo en este dispositivo.';

  @override
  String get authLogoAlt => 'MINIMU';

  @override
  String get authImageAlt => 'Ilustración de MINIMU';

  @override
  String get authTagline => 'Plataforma académica institucional';

  @override
  String get authBackToLogin => 'Volver al inicio de sesión';

  @override
  String get authFieldsEmail => 'Correo electrónico';

  @override
  String get authFieldsEmailPlaceholder => 'tu@colegio.edu.co';

  @override
  String get authFieldsPassword => 'Contraseña';

  @override
  String get authFieldsPasswordPlaceholder => 'Tu contraseña';

  @override
  String get authFieldsShowPassword => 'Mostrar contraseña';

  @override
  String get authFieldsHidePassword => 'Ocultar contraseña';

  @override
  String get authLoginCaption =>
      'Toda la gestión académica de tu colegio, en un solo lugar.';

  @override
  String get authLoginHeading => 'Bienvenido de nuevo';

  @override
  String get authLoginSubheading => 'Ingresa con tu cuenta institucional';

  @override
  String get authLoginSubmit => 'Ingresar';

  @override
  String get authLoginSubmitting => 'Ingresando…';

  @override
  String get authLoginForgot => '¿Olvidaste tu contraseña?';

  @override
  String get authLoginNewSchool => '¿Tu colegio aún no usa MINIMU?';

  @override
  String get authLoginRegister => 'Solicita acceso';

  @override
  String get authLoginFeatureMulti => 'Multi-institución';

  @override
  String get authLoginFeatureAcademic => 'Gestión académica';

  @override
  String get authLoginFeatureSecure => 'Acceso seguro';

  @override
  String get authOtpHeading => 'Verificación en dos pasos';

  @override
  String get authOtpHint => 'Enviamos un código de 6 dígitos a';

  @override
  String get authOtpYourEmail => 'tu correo';

  @override
  String authOtpBoxLabel(int n, int total) {
    return 'Dígito $n de $total';
  }

  @override
  String get authOtpVerify => 'Verificar';

  @override
  String get authOtpVerifying => 'Verificando…';

  @override
  String get authOtpRemaining => 'Tiempo restante';

  @override
  String get authOtpExpiring => '¡Código por expirar!';

  @override
  String get authOtpExpired => 'El código expiró. Solicita uno nuevo.';

  @override
  String get authOtpResend => 'Reenviar código';

  @override
  String authOtpResendIn(String time) {
    return 'Reenviar en $time';
  }

  @override
  String get authOtpResending => 'Enviando…';

  @override
  String get authOtpResent => 'Te enviamos un nuevo código.';

  @override
  String get authOtpPaste => 'Puedes pegar el código completo.';

  @override
  String get authResetCaption =>
      'Recupera el acceso a tu cuenta de forma segura.';

  @override
  String get authResetRequestHeading => 'Restablecer contraseña';

  @override
  String get authResetRequestIntro =>
      'Escribe tu correo y te enviaremos un enlace para crear una nueva contraseña.';

  @override
  String get authResetSend => 'Enviar enlace';

  @override
  String get authResetSending => 'Enviando…';

  @override
  String get authResetSentHeading => 'Revisa tu bandeja';

  @override
  String get authResetSentBody =>
      'Si el correo está registrado, recibirás un enlace para restablecer tu contraseña. Revisa también la carpeta de spam.';

  @override
  String get authResetNewHeading => 'Crea tu nueva contraseña';

  @override
  String get authResetNewIntro =>
      'Elige una contraseña segura que no uses en otros sitios.';

  @override
  String get authResetNewPassword => 'Nueva contraseña';

  @override
  String get authResetConfirmPassword => 'Confirmar contraseña';

  @override
  String get authResetChange => 'Cambiar contraseña';

  @override
  String get authResetChanging => 'Guardando…';

  @override
  String get authResetRuleMin => 'Al menos 8 caracteres';

  @override
  String get authResetRuleMix => 'Letras y números';

  @override
  String get authResetRuleMatch => 'Las contraseñas coinciden';

  @override
  String get authResetStrength => 'Seguridad';

  @override
  String get authResetStrength0 => 'Muy débil';

  @override
  String get authResetStrength1 => 'Débil';

  @override
  String get authResetStrength2 => 'Aceptable';

  @override
  String get authResetStrength3 => 'Buena';

  @override
  String get authResetStrength4 => 'Excelente';

  @override
  String get authResetSuccessHeading => '¡Listo!';

  @override
  String get authResetSuccessBody =>
      'Tu contraseña fue actualizada correctamente. Te llevamos al inicio de sesión en unos segundos.';

  @override
  String get authResetGoLogin => 'Ir al inicio de sesión';

  @override
  String get authErrorsGeneric =>
      'Ocurrió un error inesperado. Inténtalo de nuevo.';

  @override
  String get authErrorsNetwork =>
      'No pudimos conectar con el servidor. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authErrorsInvalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String authErrorsAttemptsLeft(int count) {
    return 'Correo o contraseña incorrectos. Te quedan $count intentos antes de bloquear tu cuenta.';
  }

  @override
  String get authErrorsAttemptsLeftOne =>
      'Correo o contraseña incorrectos. Te queda 1 intento antes de bloquear tu cuenta.';

  @override
  String authErrorsLocked(int minutes) {
    return 'Tu cuenta está bloqueada por $minutes minutos por demasiados intentos fallidos.';
  }

  @override
  String authErrorsLockedUntil(String time) {
    return 'Tu cuenta está bloqueada temporalmente. Podrás volver a intentarlo en $time.';
  }

  @override
  String get authErrorsLockedTitle => 'Cuenta bloqueada temporalmente';

  @override
  String get authErrorsInactive =>
      'Tu cuenta está inactiva. Contacta al administrador de tu institución.';

  @override
  String get authErrorsInvalidOtp => 'El código es incorrecto o ya expiró.';

  @override
  String get authErrorsEmailRequired => 'Escribe tu correo electrónico.';

  @override
  String get authErrorsEmailInvalid =>
      'Escribe un correo válido, por ejemplo nombre@colegio.edu.co.';

  @override
  String get authErrorsPasswordRequired => 'Escribe tu contraseña.';

  @override
  String get authErrorsPasswordMin =>
      'La contraseña debe tener al menos 8 caracteres.';

  @override
  String get authErrorsPasswordsMismatch => 'Las contraseñas no coinciden.';

  @override
  String get authErrorsResetSend =>
      'No pudimos enviar el correo. Inténtalo de nuevo más tarde.';

  @override
  String get authErrorsResetInvalid =>
      'El enlace es inválido o ya expiró. Solicita uno nuevo.';

  @override
  String get authErrorsResendFailed =>
      'No pudimos reenviar el código. Inténtalo de nuevo.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navStudents => 'Estudiantes';

  @override
  String get navTeachers => 'Docentes';

  @override
  String get navAcademic => 'Académico';

  @override
  String get navGrades => 'Notas';

  @override
  String get navChat => 'Chat';

  @override
  String get navCalendar => 'Calendario';

  @override
  String get navSettings => 'Configuración';

  @override
  String get navAnalytics => 'Analítica';

  @override
  String get navCourses => 'Mis cursos';

  @override
  String get navActivities => 'Actividades';

  @override
  String get navGradebook => 'Calificaciones';

  @override
  String get navMyGrades => 'Mis notas';

  @override
  String get navInstitutions => 'Instituciones';

  @override
  String get navRequests => 'Solicitudes';

  @override
  String get navUsers => 'Usuarios';

  @override
  String get navStaff => 'Personal';

  @override
  String get navHome => 'Inicio';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navForum => 'Foro';

  @override
  String get navSupport => 'Soporte';

  @override
  String get navMore => 'Más';

  @override
  String get rolesSUPERADMIN => 'Super administrador';

  @override
  String get rolesRECTOR => 'Rector';

  @override
  String get rolesADMIN => 'Administrador';

  @override
  String get rolesDIRECTOR => 'Director académico';

  @override
  String get rolesTEACHER => 'Docente';

  @override
  String get rolesSTUDENT => 'Estudiante';

  @override
  String get rolesPARENT => 'Padre / Acudiente';

  @override
  String get shellSkipToContent => 'Saltar al contenido';

  @override
  String get shellMenuLabel => 'Menú principal';

  @override
  String get shellOpenMenu => 'Abrir menú';

  @override
  String get shellCloseMenu => 'Cerrar menú';

  @override
  String get shellCollapse => 'Contraer menú lateral';

  @override
  String get shellExpand => 'Expandir menú lateral';

  @override
  String get shellBreadcrumbs => 'Ruta de navegación';

  @override
  String get shellNotifications => 'Notificaciones';

  @override
  String get shellNotificationsEmpty => 'No tienes notificaciones';

  @override
  String get shellNotificationsError =>
      'No se pudieron cargar las notificaciones.';

  @override
  String shellNotificationsNew(int count) {
    return '$count nuevas';
  }

  @override
  String get shellNotificationUSER_CREATED => 'Se creó tu cuenta';

  @override
  String get shellNotificationCREDENTIALS_SENT =>
      'Te enviamos tus credenciales';

  @override
  String get shellNotificationGRADE_PUBLISHED => 'Se publicó una nota';

  @override
  String get shellNotificationOther => 'Nueva notificación';

  @override
  String get shellUserMenu => 'Menú de usuario';

  @override
  String get shellLogout => 'Cerrar sesión';

  @override
  String get shellDefaultInstitution => 'Mi institución';

  @override
  String get shellParentNoChildren => 'Sin hijos vinculados';

  @override
  String get shellParentContact => 'Contacta al rector';

  @override
  String get shellParentNoGrade => 'Sin grado';

  @override
  String get shellParentPick => 'Elegir hijo';

  @override
  String get shellParentBlockedTitle => 'Acceso no disponible';

  @override
  String get shellParentBlockedBody =>
      'El módulo de padres de familia no está habilitado para esta institución. Contacta al rector si crees que esto es un error.';

  @override
  String get shellLogoutConfirm => '¿Estás seguro de que deseas cerrar sesión?';

  @override
  String get shellMoreSections => 'Más secciones';
}

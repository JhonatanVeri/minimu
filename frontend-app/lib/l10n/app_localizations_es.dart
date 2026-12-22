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

  @override
  String get dashboardLoadError => 'No pudimos cargar los datos.';

  @override
  String get dashboardGoodMorning => 'Buenos días,';

  @override
  String get dashboardGoodAfternoon => 'Buenas tardes,';

  @override
  String get dashboardGoodEvening => 'Buenas noches,';

  @override
  String get dashboardViewAll => 'Ver todas';

  @override
  String get dashboardView => 'Ver';

  @override
  String get dashboardQuickActions => 'Acciones rápidas';

  @override
  String get dashboardNotices => 'Avisos';

  @override
  String get dashboardNoticesEmpty => 'Sin avisos pendientes';

  @override
  String get dashboardRectorSubtitle => 'Resumen de tu institución';

  @override
  String get dashboardRectorStudents => 'Estudiantes';

  @override
  String get dashboardRectorStudentsHint => 'matriculados';

  @override
  String get dashboardRectorTeachers => 'Docentes';

  @override
  String get dashboardRectorTeachersHint => 'activos';

  @override
  String get dashboardRectorSubjects => 'Materias';

  @override
  String get dashboardRectorSubjectsHint => 'registradas';

  @override
  String get dashboardRectorGroups => 'Grupos';

  @override
  String get dashboardRectorGroupsHint => 'activos';

  @override
  String get dashboardRectorActivePeriod => 'Período académico activo';

  @override
  String get dashboardRectorInProgress => 'En curso';

  @override
  String get dashboardRectorNoPeriod => 'Sin período definido';

  @override
  String get dashboardRectorQaEnroll => 'Matricular estudiante';

  @override
  String get dashboardRectorQaTeacher => 'Registrar docente';

  @override
  String get dashboardRectorQaSubjects => 'Gestionar materias';

  @override
  String get dashboardRectorQaGrades => 'Ver calificaciones';

  @override
  String get dashboardRectorSummary => 'Resumen institucional';

  @override
  String get dashboardRectorTotalPeriods => 'Total de períodos';

  @override
  String get dashboardTeacherSubtitle => 'Tus cursos y actividades';

  @override
  String get dashboardTeacherActiveCourses => 'Cursos activos';

  @override
  String get dashboardTeacherThisPeriod => 'este período';

  @override
  String get dashboardTeacherTotalCourses => 'Total de cursos';

  @override
  String get dashboardTeacherAssigned => 'asignados';

  @override
  String get dashboardTeacherGroups => 'Grupos';

  @override
  String get dashboardTeacherGroupsHint => 'a tu cargo';

  @override
  String get dashboardTeacherMyActive => 'Mis cursos activos';

  @override
  String dashboardTeacherCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '# cursos',
      one: '# curso',
    );
    return '$_temp0';
  }

  @override
  String get dashboardTeacherNoActive =>
      'No tienes cursos activos este período';

  @override
  String dashboardTeacherGroup(String name) {
    return 'Grupo $name';
  }

  @override
  String get dashboardTeacherQaCourses => 'Ver mis cursos';

  @override
  String get dashboardTeacherQaActivity => 'Crear actividad';

  @override
  String get dashboardTeacherQaGrade => 'Registrar nota';

  @override
  String get dashboardTeacherSummary => 'Resumen';

  @override
  String get dashboardStudentSubtitle => 'Tu progreso académico';

  @override
  String get dashboardStudentAverage => 'Promedio general';

  @override
  String get dashboardStudentRecorded => 'Notas registradas';

  @override
  String get dashboardStudentGrade => 'Grado';

  @override
  String get dashboardStudentGroup => 'Grupo';

  @override
  String get dashboardStudentLatest => 'Últimas calificaciones';

  @override
  String get dashboardStudentNoGrades => 'Sin calificaciones aún';

  @override
  String get dashboardStudentSubjectFallback => 'Materia';

  @override
  String get dashboardStudentInfo => 'Mi información';

  @override
  String get dashboardStudentDocument => 'Documento';

  @override
  String get dashboardStudentEnrolled => 'Matriculado';

  @override
  String get dashboardStudentInstitution => 'Institución';

  @override
  String get dashboardStudentCalendar => 'Calendario académico';

  @override
  String get dashboardStudentCalendarHint =>
      'Consulta eventos y fechas importantes';

  @override
  String dashboardParentViewing(String name) {
    return 'Viendo a $name';
  }

  @override
  String get dashboardAdminSubtitle => 'Panel de administración global';

  @override
  String get dashboardAdminInstitutions => 'Instituciones activas';

  @override
  String dashboardAdminInstitutionsHint(int count, String suspended) {
    return '$count registradas · $suspended suspendidas';
  }

  @override
  String get dashboardAdminPending => 'Solicitudes pendientes';

  @override
  String get dashboardAdminPendingHint => 'en espera de revisión';

  @override
  String get dashboardAdminApproved => 'Solicitudes aprobadas';

  @override
  String dashboardAdminApprovedHint(int count) {
    return '$count rechazadas';
  }

  @override
  String get dashboardAdminUsers => 'Usuarios totales';

  @override
  String dashboardAdminUsersHint(int count) {
    return '$count activos';
  }

  @override
  String get dashboardAdminRequestsPanel => 'Solicitudes de acceso';

  @override
  String get dashboardAdminRejected => 'Rechazadas';

  @override
  String get dashboardAdminUsersByRole => 'Usuarios por rol';

  @override
  String get dashboardAdminOthers => 'Otros';

  @override
  String get dashboardAdminRecentInstitutions => 'Últimas instituciones';

  @override
  String get dashboardAdminNoInstitutions => 'Aún no hay instituciones';

  @override
  String get dashboardAdminStatusActive => 'Activa';

  @override
  String get dashboardAdminStatusSuspended => 'Suspendida';

  @override
  String get dashboardAdminRecentActivity => 'Actividad reciente';

  @override
  String get dashboardAdminNoActivity => 'Sin actividad reciente';

  @override
  String get dashboardAdminDelivered => 'Entregado';

  @override
  String get dashboardAdminFailed => 'Falló el envío';

  @override
  String get dashboardAppSummary => 'Resumen';

  @override
  String get dashboardAppMyPerformance => 'Mi rendimiento';

  @override
  String get dashboardAppMyChildren => 'Mis hijos';

  @override
  String get dashboardAppSystemSummary => 'Resumen del sistema';

  @override
  String get dashboardAppPeriods => 'Períodos académicos';

  @override
  String get dashboardAppAnalyticsStat => 'Analítica';

  @override
  String get dashboardAppAnalyticsView => 'Ver';

  @override
  String get dashboardAppMyCourses => 'Mis cursos';

  @override
  String get dashboardAppStudentsStat => 'Estudiantes';

  @override
  String get dashboardAppPendingActivities =>
      'Actividades pendientes de entrega';

  @override
  String get dashboardAppInstitutionsStat => 'Instituciones';

  @override
  String get dashboardAppPendingRequests => 'Solicitudes pendientes';

  @override
  String get dashboardAppRegisteredUsers => 'Usuarios registrados';

  @override
  String get dashboardAppContactAdmin =>
      'Contacta al administrador para vincular la cuenta de tu hijo';

  @override
  String get dashboardAppRStaff => 'Personal docente';

  @override
  String get dashboardAppRStaffSub => 'Gestionar docentes y administrativos';

  @override
  String get dashboardAppRAcademic => 'Gestión académica';

  @override
  String get dashboardAppRAcademicSub => 'Períodos, grados y cursos';

  @override
  String get dashboardAppRGrades => 'Calificaciones';

  @override
  String get dashboardAppRGradesSub => 'Revisar notas y rendimiento';

  @override
  String get dashboardAppRAnalytics => 'Analítica institucional';

  @override
  String get dashboardAppRAnalyticsSub =>
      'Estadísticas y reportes de desempeño';

  @override
  String get dashboardAppRCalendar => 'Calendario institucional';

  @override
  String get dashboardAppRCalendarSub => 'Eventos y fechas importantes';

  @override
  String get dashboardAppTCourses => 'Mis cursos';

  @override
  String get dashboardAppTCoursesSub => 'Ver y gestionar tus grupos';

  @override
  String get dashboardAppTActivities => 'Actividades';

  @override
  String get dashboardAppTActivitiesSub => 'Tareas, foros y evaluaciones';

  @override
  String get dashboardAppTGrades => 'Calificaciones';

  @override
  String get dashboardAppTGradesSub => 'Registrar y revisar notas';

  @override
  String get dashboardAppTForum => 'Foro';

  @override
  String get dashboardAppTForumSub => 'Discusión con estudiantes';

  @override
  String get dashboardAppTCalendar => 'Calendario';

  @override
  String get dashboardAppTCalendarSub => 'Eventos y fechas académicas';

  @override
  String get dashboardAppEGrades => 'Mis notas';

  @override
  String get dashboardAppEGradesSub => 'Ver calificaciones por materia';

  @override
  String get dashboardAppEActivities => 'Actividades';

  @override
  String get dashboardAppEActivitiesSub => 'Tareas y entregas pendientes';

  @override
  String get dashboardAppEForum => 'Foro';

  @override
  String get dashboardAppEForumSub => 'Discusión de cursos';

  @override
  String get dashboardAppECalendar => 'Calendario';

  @override
  String get dashboardAppECalendarSub => 'Eventos y fechas académicas';

  @override
  String get dashboardAppPGrades => 'Ver calificaciones';

  @override
  String get dashboardAppPGradesSub => 'Notas y rendimiento de tus hijos';

  @override
  String get dashboardAppPActivities => 'Actividades';

  @override
  String get dashboardAppPActivitiesSub => 'Tareas y evaluaciones de tus hijos';

  @override
  String get dashboardAppPCalendar => 'Calendario escolar';

  @override
  String get dashboardAppPCalendarSub => 'Eventos, evaluaciones y fechas';

  @override
  String get dashboardAppPChat => 'Chat';

  @override
  String get dashboardAppPChatSub => 'Comunicación con docentes';

  @override
  String get dashboardAppSInstitutions => 'Instituciones';

  @override
  String get dashboardAppSInstitutionsSub =>
      'Gestionar todas las instituciones registradas';

  @override
  String get dashboardAppSRequests => 'Solicitudes';

  @override
  String get dashboardAppSRequestsSub =>
      'Aprobar o rechazar solicitudes de nuevas instituciones';

  @override
  String get dashboardAppSUsers => 'Usuarios';

  @override
  String get dashboardAppSUsersSub =>
      'Ver y crear cuentas de usuario en el sistema';

  @override
  String get dashboardAppSSettings => 'Configuración';

  @override
  String get dashboardAppSSettingsSub => 'Ajustes del sistema y perfil';
}

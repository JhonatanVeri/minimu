// =============================================================================
// Archivo      : lib/core/constants/api_constants.dart
// Descripción  : Centraliza todas las rutas del API REST de MINIMU. Cada
//                constante es un path relativo que se concatena al baseUrl
//                del cliente Dio configurado en dio_client.dart.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : core/config/app_config.dart
// =============================================================================

import '../config/app_config.dart';

// -----------------------------------------------------------------------------
// Clase        : ApiConstants
// Tipo         : Clase de constantes (solo campos estáticos)
// Descripción  : Repositorio de todos los endpoints del API REST de MINIMU.
//                Los paths son relativos al baseUrl; se concatenan
//                automáticamente por el cliente Dio. Agrupa los endpoints por
//                dominio: auth, instituciones, académico, estudiantes, notas,
//                solicitudes, analytics, soporte y LMS.
// Atributos    : baseUrl          — URL base obtenida de AppConfig
//                login/logout/... — rutas de autenticación y 2FA
//                institutions/staff/... — rutas de gestión institucional
//                periods/grades/groups/... — rutas académicas
//                students/gradeRecords — rutas de estudiantes y notas
//                lmsWeeks/lmsActivities/... — rutas del módulo LMS
// Uso          : dio.get(ApiConstants.periods, queryParameters: {...})
// -----------------------------------------------------------------------------
class ApiConstants {
  static const String baseUrl = AppConfig.apiBaseUrl;

  // Auth
  static const String login = '/auth/login/';
  static const String logout = '/auth/logout/';
  static const String refresh = '/auth/refresh/';
  static const String verify2fa = '/auth/2fa/verify/';
  static const String passwordResetRequest = '/auth/password/reset/';
  static const String passwordResetConfirm = '/auth/password/confirm/';
  static const String passwordChange       = '/auth/me/password/';

  // Institutions
  static const String institutions = '/institutions/';
  static const String staff = '/institutions/staff/';
  static const String academicConfig = '/institutions/config/';

  // Academic
  static const String periods = '/academic/periods/';
  static const String grades = '/academic/grades/';
  static const String groups = '/academic/groups/';
  static const String subjects = '/academic/subjects/';
  static const String courses = '/academic/courses/';

  // Students
  static const String students = '/students/';

  // Grades (notas)
  static const String gradeRecords = '/grades/';

  // Requests (solicitudes)
  static const String requests = '/solicitudes/';

  // Analytics
  static const String analytics = '/analytics/';

  // Soporte
  static const String supportTickets = '/support/tickets/';

  // LMS
  static const String lmsWeeks         = '/lms/weeks/';
  static const String lmsActivities    = '/lms/activities/';
  static const String lmsSubmissions   = '/lms/submissions/';
  static const String lmsFormResponses = '/lms/form-responses/';
  static const String lmsCourseStatus  = '/lms/course-status/';
  // Forum endpoints are built dynamically:
  //   GET/POST /lms/activities/<id>/forum/
  //   DELETE   /lms/forum-posts/<id>/
}

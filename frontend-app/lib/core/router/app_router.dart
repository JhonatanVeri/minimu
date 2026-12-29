// =============================================================================
// Archivo      : lib/core/router/app_router.dart
// Descripción  : Configuración de GoRouter con redirección por rol basada en
//                AuthCubit. Define ShellRoutes por rol y lógica de guard.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : go_router, flutter_bloc, auth_cubit, user_model, shells y screens
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/domain/auth_cubit.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/notifications/notifications_screen.dart';

// ── Superadmin ──────────────────────────────────────────────────────────────
import '../../features/superadmin/presentation/sa_shell.dart';
import '../../features/superadmin/presentation/screens/sa_dashboard_screen.dart';
import '../../features/superadmin/presentation/screens/sa_institutions_screen.dart';
import '../../features/superadmin/presentation/screens/sa_institution_detail_screen.dart';
import '../../features/auth/domain/institution_model.dart';
import '../../features/superadmin/presentation/screens/sa_requests_screen.dart';
import '../../features/superadmin/presentation/screens/sa_usuarios_screen.dart';
import '../../features/superadmin/presentation/screens/sa_config_screen.dart';
import '../../features/superadmin/presentation/screens/sa_soporte_screen.dart';

// ── Rector / Admin / Director ───────────────────────────────────────────────
import '../../features/rector/presentation/rector_shell.dart';
import '../../features/rector/presentation/screens/r_dashboard_screen.dart';
import '../../features/rector/presentation/screens/r_staff_screen.dart';
import '../../features/rector/presentation/screens/r_academico_screen.dart';
import '../../features/rector/presentation/screens/r_cursos_screen.dart';
import '../../features/rector/presentation/screens/r_estudiantes_screen.dart';
import '../../features/rector/presentation/screens/r_notas_screen.dart';
import '../../features/rector/presentation/screens/r_analytics_screen.dart';
import '../../features/rector/presentation/screens/r_calendario_screen.dart';
import '../../features/rector/presentation/screens/r_chat_screen.dart';
import '../../features/rector/presentation/screens/r_configuracion_screen.dart';

// ── Docente ─────────────────────────────────────────────────────────────────
import '../../features/teacher/presentation/teacher_shell.dart';
import '../../features/teacher/presentation/screens/t_dashboard_screen.dart';
import '../../features/teacher/presentation/screens/t_cursos_screen.dart';
import '../../features/teacher/presentation/screens/t_actividades_screen.dart';
import '../../features/teacher/presentation/screens/t_calificaciones_screen.dart';
import '../../features/teacher/presentation/screens/t_calendario_screen.dart';
import '../../features/teacher/presentation/screens/t_chat_screen.dart';
import '../../features/teacher/presentation/screens/t_foro_screen.dart';
import '../../features/teacher/presentation/screens/t_configuracion_screen.dart';

// ── Estudiante ──────────────────────────────────────────────────────────────
import '../../features/student/presentation/student_shell.dart';
import '../../features/student/presentation/screens/e_dashboard_screen.dart';
import '../../features/student/presentation/screens/e_notas_screen.dart';
import '../../features/student/presentation/screens/e_actividades_screen.dart';
import '../../features/student/presentation/screens/e_calendario_screen.dart';
import '../../features/student/presentation/screens/e_chat_screen.dart';
import '../../features/student/presentation/screens/e_foro_screen.dart';
import '../../features/student/presentation/screens/e_configuracion_screen.dart';

// ── Padre ───────────────────────────────────────────────────────────────────
import '../../features/parent/presentation/parent_shell.dart';
import '../../features/parent/presentation/screens/p_dashboard_screen.dart';
import '../../features/parent/presentation/screens/p_notas_screen.dart';
import '../../features/parent/presentation/screens/p_calendario_screen.dart';
import '../../features/parent/presentation/screens/p_chat_screen.dart';
import '../../features/parent/presentation/screens/p_configuracion_screen.dart';

// ···············································································
// Función      : buildRouter
// Descripción  : Crea la instancia GoRouter con guard basado en AuthCubit.
//                La función redirect actúa como guard de sesión: si no
//                autenticado envía a '/'; si autenticado en ruta pública
//                envía al dashboard del rol; durante la espera de OTP no
//                redirige.
// Parámetros   : authCubit — instancia global de AuthCubit
// Retorna      : GoRouter configurado
// ···············································································
GoRouter buildRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthListenable(authCubit),
    redirect: (context, state) {
      final auth = authCubit.state;
      final loc = state.matchedLocation;
      final isHome    = loc == '/';
      final isPublic  = loc.startsWith('/login') || loc.startsWith('/otp');
      final isResetPw = loc.startsWith('/reset-password');
      final anyPublic = isHome || isPublic || isResetPw;

      if (auth is AuthInitial || auth is AuthLoading) return null;
      if (auth is AuthAwaitingOtp) return null;
      if (auth is AuthUnauthenticated) return anyPublic ? null : '/';
      if (auth is AuthAuthenticated) {
        if (isHome || isPublic) return _homeForRole(auth.user.role);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/',      builder: (_, _) => const HomeScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (_, state) {
          final token = state.uri.queryParameters['token'];
          return ResetPasswordScreen(token: token);
        },
      ),
      GoRoute(
        path: '/otp',
        // Sin los datos del login (recarga o enlace directo) no hay nada que verificar
        redirect: (_, state) => state.extra is Map<String, dynamic> ? null : '/login',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return OtpScreen(
            userId: extra['userId'] as String,
            emailHint: extra['emailHint'] as String,
            email: extra['email'] as String,
            password: extra['password'] as String,
            retryAfter: (extra['retryAfter'] as int?) ?? 600,
          );
        },
      ),

      // ── SUPERADMIN ────────────────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => SaShell(child: child),
        routes: [
          GoRoute(path: '/sa/dashboard',     builder: (_, _) => const SaDashboardScreen()),
          GoRoute(path: '/sa/instituciones', builder: (_, _) => const SaInstitutionsScreen()),
          GoRoute(
            path: '/sa/instituciones/detail',
            builder: (_, state) => SaInstitutionDetailScreen(
              institution: state.extra as InstitutionModel,
            ),
          ),
          GoRoute(path: '/sa/solicitudes',   builder: (_, _) => const SaRequestsScreen()),
          GoRoute(path: '/sa/usuarios',      builder: (_, _) => const SaUsuariosScreen()),
          GoRoute(path: '/sa/soporte',       builder: (_, _) => const SaSoporteScreen()),
          GoRoute(path: '/sa/config',        builder: (_, _) => const SaConfigScreen()),
          GoRoute(path: '/sa/notifications', builder: (_, _) => const NotificationsScreen()),
        ],
      ),

      // ── RECTOR / ADMIN / DIRECTOR ─────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => RectorShell(child: child),
        routes: [
          GoRoute(path: '/r/dashboard',     builder: (_, _) => const RDashboardScreen()),
          GoRoute(path: '/r/staff',         builder: (_, _) => const RStaffScreen()),
          GoRoute(path: '/r/cursos',        builder: (_, _) => const RCursosScreen()),
          GoRoute(path: '/r/academico',     builder: (_, _) => const RAcademicoScreen()),
          GoRoute(path: '/r/estudiantes',   builder: (_, _) => const REstudiantesScreen()),
          GoRoute(path: '/r/notas',         builder: (_, _) => const RNotasScreen()),
          GoRoute(path: '/r/analytics',     builder: (_, _) => const RAnalyticsScreen()),
          GoRoute(path: '/r/calendario',    builder: (_, _) => const RCalendarioScreen()),
          GoRoute(path: '/r/chat',          builder: (_, _) => const RChatScreen()),
          GoRoute(path: '/r/configuracion', builder: (_, _) => const RConfiguracionScreen()),
          GoRoute(path: '/r/notifications', builder: (_, _) => const NotificationsScreen()),
        ],
      ),

      // ── DOCENTE ───────────────────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => TeacherShell(child: child),
        routes: [
          GoRoute(path: '/t/dashboard',      builder: (_, _) => const TDashboardScreen()),
          GoRoute(path: '/t/cursos',         builder: (_, _) => const TCursosScreen()),
          GoRoute(path: '/t/actividades',    builder: (_, _) => const TActividadesScreen()),
          GoRoute(path: '/t/calificaciones', builder: (_, _) => const TCalificacionesScreen()),
          GoRoute(path: '/t/calendario',     builder: (_, _) => const TCalendarioScreen()),
          GoRoute(path: '/t/foro',           builder: (_, _) => const TForoScreen()),
          GoRoute(path: '/t/chat',           builder: (_, _) => const TChatScreen()),
          GoRoute(path: '/t/configuracion',  builder: (_, _) => const TConfiguracionScreen()),
          GoRoute(path: '/t/notifications',  builder: (_, _) => const NotificationsScreen()),
        ],
      ),

      // ── ESTUDIANTE ────────────────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => StudentShell(child: child),
        routes: [
          GoRoute(path: '/e/dashboard',     builder: (_, _) => const EDashboardScreen()),
          GoRoute(path: '/e/notas',         builder: (_, _) => const ENotasScreen()),
          GoRoute(path: '/e/actividades',   builder: (_, _) => const EActividadesScreen()),
          GoRoute(path: '/e/calendario',    builder: (_, _) => const ECalendarioScreen()),
          GoRoute(path: '/e/foro',          builder: (_, _) => const EForoScreen()),
          GoRoute(path: '/e/chat',          builder: (_, _) => const EChatScreen()),
          GoRoute(path: '/e/configuracion', builder: (_, _) => const EConfiguracionScreen()),
          GoRoute(path: '/e/notifications', builder: (_, _) => const NotificationsScreen()),
        ],
      ),

      // ── PADRE ─────────────────────────────────────────────────────────────
      ShellRoute(
        builder: (_, _, child) => ParentShell(child: child),
        routes: [
          GoRoute(path: '/p/dashboard',     builder: (_, _) => const PDashboardScreen()),
          GoRoute(path: '/p/notas',         builder: (_, _) => const PNotasScreen()),
          GoRoute(path: '/p/calendario',    builder: (_, _) => const PCalendarioScreen()),
          GoRoute(path: '/p/chat',          builder: (_, _) => const PChatScreen()),
          GoRoute(path: '/p/configuracion', builder: (_, _) => const PConfiguracionScreen()),
          GoRoute(path: '/p/notifications', builder: (_, _) => const NotificationsScreen()),
        ],
      ),
    ],
  );
}

// ···············································································
// Función      : _homeForRole
// Descripción  : Retorna la ruta del dashboard correspondiente al rol del
//                usuario autenticado.
// Parámetros   : role — UserRole del usuario
// Retorna      : String — ruta GoRouter del dashboard inicial
// ···············································································
String _homeForRole(UserRole role) => switch (role) {
  UserRole.superadmin                                    => '/sa/dashboard',
  UserRole.rector || UserRole.admin || UserRole.director => '/r/dashboard',
  UserRole.teacher                                       => '/t/dashboard',
  UserRole.student                                       => '/e/dashboard',
  UserRole.parent                                        => '/p/dashboard',
};

// -----------------------------------------------------------------------------
// Clase        : _AuthListenable
// Tipo         : ChangeNotifier (adaptador para GoRouter)
// Descripción  : Escucha cambios en AuthCubit y notifica a GoRouter para que
//                reevalúe la lógica de redirección ante cada cambio de estado.
// -----------------------------------------------------------------------------
class _AuthListenable extends ChangeNotifier {
  _AuthListenable(AuthCubit cubit) {
    cubit.stream.listen((_) => notifyListeners());
  }
}

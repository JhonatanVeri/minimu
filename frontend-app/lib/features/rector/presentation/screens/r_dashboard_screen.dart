// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_dashboard_screen.dart
// Descripción  : Dashboard principal para roles rector, admin y director.
//                Muestra un banner de bienvenida, estadísticas clave (staff,
//                estudiantes, períodos) y accesos rápidos a los módulos.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, app_theme, dashboard_widgets,
//                auth_cubit, rector_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _RDashState {}
class _RDashLoading extends _RDashState {}
class _RDashLoaded extends _RDashState {
  final Map<String, int> data;
  _RDashLoaded(this.data);
}
class _RDashError extends _RDashState {
  final String msg;
  _RDashError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _RDashCubit extends Cubit<_RDashState> {
  final String instId;
  _RDashCubit(this.instId) : super(_RDashLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await rectorRepository.getDashboardStats(instId);
      emit(_RDashLoaded(data));
    } catch (e) {
      emit(_RDashError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_RDashLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class RDashboardScreen extends StatelessWidget {
  const RDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _RDashCubit(instId),
      child: const _RDashView(),
    );
  }
}

class _RDashView extends StatelessWidget {
  const _RDashView();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_RDashCubit>().state;

    final roleLabel = switch (user?.role.name) {
      'rector'   => 'RECTOR',
      'admin'    => 'ADMINISTRADOR',
      'director' => 'DIRECTOR',
      _          => 'GESTIÓN',
    };

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_RDashCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            WelcomeBanner(
              userName:        user?.name ?? '',
              institutionName: inst?.name,
              roleLabel:       roleLabel,
              gradientColors:  const [AppColors.darkGreen, Color(0xFF2E5E1E)],
            ),
            const SizedBox(height: 24),

            const SectionHeader('Resumen'),
            const SizedBox(height: 12),

            if (dashState is _RDashLoading)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator()))
            else if (dashState is _RDashError)
              DashboardErrorCard(message: dashState.msg)
            else if (dashState is _RDashLoaded)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Docentes',
                          value: '${dashState.data['staff'] ?? 0}',
                          icon:  Icons.people_outline,
                          color: AppColors.mediumGreen,
                          onTap: () => context.go('/r/staff'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Estudiantes',
                          value: '${dashState.data['students'] ?? 0}',
                          icon:  Icons.school_outlined,
                          color: AppColors.gold,
                          onTap: () => context.go('/r/estudiantes'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Períodos\nacadémicos',
                          value: '${dashState.data['periods'] ?? 0}',
                          icon:  Icons.calendar_month_outlined,
                          color: const Color(0xFF0284C7),
                          onTap: () => context.go('/r/academico'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Analítica',
                          value: 'Ver',
                          icon:  Icons.bar_chart_outlined,
                          color: const Color(0xFF7C3AED),
                          onTap: () => context.go('/r/analytics'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

            const SizedBox(height: 24),
            const SectionHeader('Accesos rápidos'),
            const SizedBox(height: 12),

            QuickTile(
              icon:        Icons.people_outline,
              label:       'Personal docente',
              subtitle:    'Gestionar docentes y administrativos',
              accentColor: AppColors.mediumGreen,
              onTap:       () => context.go('/r/staff'),
            ),
            QuickTile(
              icon:        Icons.school_outlined,
              label:       'Gestión académica',
              subtitle:    'Períodos, grados y cursos',
              accentColor: const Color(0xFF0284C7),
              onTap:       () => context.go('/r/academico'),
            ),
            QuickTile(
              icon:        Icons.grade_outlined,
              label:       'Calificaciones',
              subtitle:    'Revisar notas y rendimiento',
              accentColor: AppColors.gold,
              onTap:       () => context.go('/r/notas'),
            ),
            QuickTile(
              icon:        Icons.bar_chart_outlined,
              label:       'Analítica institucional',
              subtitle:    'Estadísticas y reportes de desempeño',
              accentColor: const Color(0xFF7C3AED),
              onTap:       () => context.go('/r/analytics'),
            ),
            QuickTile(
              icon:        Icons.event_outlined,
              label:       'Calendario institucional',
              subtitle:    'Eventos y fechas importantes',
              accentColor: AppColors.textMuted,
              onTap:       () => context.go('/r/calendario'),
            ),
          ],
        ),
      ),
    );
  }
}

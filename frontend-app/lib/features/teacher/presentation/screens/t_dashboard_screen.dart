// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_dashboard_screen.dart
// Descripción  : Dashboard principal para el rol docente. Muestra estadísticas
//                de cursos y estudiantes únicos, además de accesos rápidos a
//                actividades, calificaciones, foro y calendario.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, app_theme, dashboard_widgets,
//                auth_cubit, teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/teacher_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _TDashState {}
class _TDashLoading extends _TDashState {}
class _TDashLoaded extends _TDashState {
  final Map<String, int> data;
  _TDashLoaded(this.data);
}
class _TDashError extends _TDashState {}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _TDashCubit extends Cubit<_TDashState> {
  final String instId;
  final String userId;
  _TDashCubit(this.instId, this.userId) : super(_TDashLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await teacherRepository.getDashboardStats(instId, userId);
      emit(_TDashLoaded(data));
    } catch (_) {
      emit(_TDashError());
    }
  }

  Future<void> reload() async {
    emit(_TDashLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class TDashboardScreen extends StatelessWidget {
  const TDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state as AuthAuthenticated?;
    final instId = authState?.institutionId ?? '';
    final userId = authState?.user.id ?? '';
    return BlocProvider(
      create: (_) => _TDashCubit(instId, userId),
      child: const _TDashView(),
    );
  }
}

class _TDashView extends StatelessWidget {
  const _TDashView();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_TDashCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_TDashCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            WelcomeBanner(
              userName:        user?.name ?? '',
              institutionName: inst?.name,
              roleLabel:       'DOCENTE',
              gradientColors:  const [Color(0xFF075985), Color(0xFF0284C7)],
            ),
            const SizedBox(height: 24),

            const SectionHeader('Resumen'),
            const SizedBox(height: 12),

            if (dashState is _TDashLoading)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator()))
            else if (dashState is _TDashError)
              const SizedBox.shrink()
            else if (dashState is _TDashLoaded)
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Mis cursos',
                      value: '${dashState.data['courses'] ?? 0}',
                      icon:  Icons.book_outlined,
                      color: const Color(0xFF0284C7),
                      onTap: () => context.go('/t/cursos'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Estudiantes',
                      value: '${dashState.data['students'] ?? 0}',
                      icon:  Icons.people_outline,
                      color: AppColors.gold,
                      onTap: () => context.go('/t/calificaciones'),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 24),
            const SectionHeader('Accesos rápidos'),
            const SizedBox(height: 12),

            QuickTile(
              icon:        Icons.book_outlined,
              label:       'Mis cursos',
              subtitle:    'Ver y gestionar tus grupos',
              accentColor: const Color(0xFF0284C7),
              onTap:       () => context.go('/t/cursos'),
            ),
            QuickTile(
              icon:        Icons.assignment_outlined,
              label:       'Actividades',
              subtitle:    'Tareas, foros y evaluaciones',
              accentColor: AppColors.mediumGreen,
              onTap:       () => context.go('/t/actividades'),
            ),
            QuickTile(
              icon:        Icons.grade_outlined,
              label:       'Calificaciones',
              subtitle:    'Registrar y revisar notas',
              accentColor: AppColors.gold,
              onTap:       () => context.go('/t/calificaciones'),
            ),
            QuickTile(
              icon:        Icons.forum_outlined,
              label:       'Foro',
              subtitle:    'Discusión con estudiantes',
              accentColor: const Color(0xFF7C3AED),
              onTap:       () => context.go('/t/foro'),
            ),
            QuickTile(
              icon:        Icons.calendar_month_outlined,
              label:       'Calendario',
              subtitle:    'Eventos y fechas académicas',
              accentColor: AppColors.textMuted,
              onTap:       () => context.go('/t/calendario'),
            ),
          ],
        ),
      ),
    );
  }
}

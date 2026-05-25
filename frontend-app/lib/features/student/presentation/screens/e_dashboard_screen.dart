// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_dashboard_screen.dart
// Descripción  : Dashboard principal del estudiante. Muestra estadísticas de
//                calificaciones, promedio general y actividades pendientes,
//                además de accesos rápidos a las secciones del módulo.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, app_theme, dashboard_widgets,
//                auth_cubit, student_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/student_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _EDashState {}
class _EDashLoading extends _EDashState {}
class _EDashLoaded extends _EDashState {
  final Map<String, dynamic> data;
  _EDashLoaded(this.data);
}
class _EDashError extends _EDashState {}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _EDashCubit extends Cubit<_EDashState> {
  _EDashCubit() : super(_EDashLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await studentRepository.getDashboardData();
      emit(_EDashLoaded(data));
    } catch (_) {
      emit(_EDashError());
    }
  }

  Future<void> reload() async {
    emit(_EDashLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class EDashboardScreen extends StatelessWidget {
  const EDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _EDashCubit(),
      child: const _EDashView(),
    );
  }
}

class _EDashView extends StatelessWidget {
  const _EDashView();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_EDashCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_EDashCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            WelcomeBanner(
              userName:        user?.name ?? '',
              institutionName: inst?.name,
              roleLabel:       'ESTUDIANTE',
              gradientColors:  const [Color(0xFF78350F), Color(0xFFC9A84C)],
            ),
            const SizedBox(height: 24),

            const SectionHeader('Mi rendimiento'),
            const SizedBox(height: 12),

            if (dashState is _EDashLoading)
              const Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator()))
            else if (dashState is _EDashError)
              const SizedBox.shrink()
            else if (dashState is _EDashLoaded)
              Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Calificaciones\nregistradas',
                          value: '${dashState.data['grades_count'] ?? 0}',
                          icon:  Icons.grade_outlined,
                          color: AppColors.gold,
                          onTap: () => context.go('/e/notas'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatCard(
                          label: 'Promedio\ngeneral',
                          value: (dashState.data['average'] as double? ?? 0.0)
                              .toStringAsFixed(1),
                          icon:  Icons.bar_chart_outlined,
                          color: AppColors.mediumGreen,
                          onTap: () => context.go('/e/notas'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  StatCard(
                    label: 'Actividades pendientes de entrega',
                    value: '${dashState.data['pending'] ?? 0}',
                    icon:  Icons.assignment_late_outlined,
                    color: (dashState.data['pending'] as int? ?? 0) > 0
                        ? const Color(0xFFDC2626)
                        : AppColors.textMuted,
                    onTap: () => context.go('/e/actividades'),
                  ),
                ],
              ),

            const SizedBox(height: 24),
            const SectionHeader('Accesos rápidos'),
            const SizedBox(height: 12),

            QuickTile(
              icon:        Icons.grade_outlined,
              label:       'Mis notas',
              subtitle:    'Ver calificaciones por materia',
              accentColor: AppColors.gold,
              onTap:       () => context.go('/e/notas'),
            ),
            QuickTile(
              icon:        Icons.assignment_outlined,
              label:       'Actividades',
              subtitle:    'Tareas y entregas pendientes',
              accentColor: AppColors.mediumGreen,
              onTap:       () => context.go('/e/actividades'),
            ),
            QuickTile(
              icon:        Icons.forum_outlined,
              label:       'Foro',
              subtitle:    'Discusión de cursos',
              accentColor: const Color(0xFF7C3AED),
              onTap:       () => context.go('/e/foro'),
            ),
            QuickTile(
              icon:        Icons.calendar_month_outlined,
              label:       'Calendario',
              subtitle:    'Eventos y fechas académicas',
              accentColor: AppColors.textMuted,
              onTap:       () => context.go('/e/calendario'),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_dashboard_screen.dart
// Descripción  : Dashboard del docente: saludo, métricas (cursos y estudiantes)
//                y accesos rápidos. Esqueleto de carga, error con reintento
//                (antes se ocultaba en silencio) y textos localizados.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/minimu_shell.dart' show roleLabel;
import '../../../auth/domain/auth_provider.dart';
import '../../data/teacher_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _TDashState {}
class _TDashLoading extends _TDashState {}
class _TDashLoaded extends _TDashState {
  final Map<String, int> data;
  _TDashLoaded(this.data);
}
class _TDashError extends _TDashState {
  final String msg;
  _TDashError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _TDashCubit extends Cubit<_TDashState> {
  final String instId;
  final String userId;
  _TDashCubit(this.instId, this.userId) : super(_TDashLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await teacherRepository.getDashboardStats(instId, userId);
      emit(_TDashLoaded(data));
    } catch (e) {
      emit(_TDashError(friendlyError(e)));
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
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_TDashCubit>().state;

    return DashboardPage(
      onRefresh: () => context.read<_TDashCubit>().reload(),
      children: [
        WelcomeBanner(
          userName: user?.name ?? '',
          institutionName: inst?.name,
          roleLabel: user == null ? '' : roleLabel(l10n, user.role),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardAppSummary),
        const SizedBox(height: AppSpacing.md),
        if (dashState is _TDashLoading)
          const StatGridSkeleton(count: 2)
        else if (dashState is _TDashError)
          DashboardErrorCard(
            message: dashState.msg,
            onRetry: () => context.read<_TDashCubit>().reload(),
          )
        else if (dashState is _TDashLoaded)
          StatGrid(children: [
            StatCard(
              label: l10n.dashboardAppMyCourses,
              value: '${dashState.data['courses'] ?? 0}',
              icon: Icons.book_outlined,
              color: g.info,
              onTap: () => context.go('/t/cursos'),
            ),
            StatCard(
              label: l10n.dashboardAppStudentsStat,
              value: '${dashState.data['students'] ?? 0}',
              icon: Icons.people_outline,
              color: g.ring,
              onTap: () => context.go('/t/calificaciones'),
            ),
          ]),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardQuickActions),
        const SizedBox(height: AppSpacing.md),
        QuickTile(
          icon: Icons.book_outlined,
          label: l10n.dashboardAppTCourses,
          subtitle: l10n.dashboardAppTCoursesSub,
          accentColor: g.info,
          onTap: () => context.go('/t/cursos'),
        ),
        QuickTile(
          icon: Icons.assignment_outlined,
          label: l10n.dashboardAppTActivities,
          subtitle: l10n.dashboardAppTActivitiesSub,
          accentColor: g.primary,
          onTap: () => context.go('/t/actividades'),
        ),
        QuickTile(
          icon: Icons.grade_outlined,
          label: l10n.dashboardAppTGrades,
          subtitle: l10n.dashboardAppTGradesSub,
          accentColor: g.ring,
          onTap: () => context.go('/t/calificaciones'),
        ),
        QuickTile(
          icon: Icons.forum_outlined,
          label: l10n.dashboardAppTForum,
          subtitle: l10n.dashboardAppTForumSub,
          accentColor: g.primary,
          onTap: () => context.go('/t/foro'),
        ),
        QuickTile(
          icon: Icons.calendar_month_outlined,
          label: l10n.dashboardAppTCalendar,
          subtitle: l10n.dashboardAppTCalendarSub,
          accentColor: g.mutedForeground,
          onTap: () => context.go('/t/calendario'),
        ),
      ],
    );
  }
}

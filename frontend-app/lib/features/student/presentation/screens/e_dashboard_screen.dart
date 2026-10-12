// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_dashboard_screen.dart
// Descripción  : Dashboard del estudiante: saludo, rendimiento (notas, promedio
//                y actividades pendientes) y accesos rápidos. Esqueleto de
//                carga, error con reintento y textos localizados.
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
import '../../data/student_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _EDashState {}
class _EDashLoading extends _EDashState {}
class _EDashLoaded extends _EDashState {
  final Map<String, dynamic> data;
  _EDashLoaded(this.data);
}
class _EDashError extends _EDashState {
  final String msg;
  _EDashError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _EDashCubit extends Cubit<_EDashState> {
  _EDashCubit() : super(_EDashLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await studentRepository.getDashboardData();
      emit(_EDashLoaded(data));
    } catch (e) {
      emit(_EDashError(friendlyError(e)));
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
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_EDashCubit>().state;

    return DashboardPage(
      onRefresh: () => context.read<_EDashCubit>().reload(),
      children: [
        WelcomeBanner(
          userName: user?.name ?? '',
          institutionName: inst?.name,
          roleLabel: user == null ? '' : roleLabel(l10n, user.role),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardAppMyPerformance),
        const SizedBox(height: AppSpacing.md),
        if (dashState is _EDashLoading)
          const StatGridSkeleton(count: 3)
        else if (dashState is _EDashError)
          DashboardErrorCard(
            message: dashState.msg,
            onRetry: () => context.read<_EDashCubit>().reload(),
          )
        else if (dashState is _EDashLoaded)
          StatGrid(children: [
            StatCard(
              label: l10n.dashboardStudentRecorded,
              value: '${dashState.data['grades_count'] ?? 0}',
              icon: Icons.grade_outlined,
              color: g.ring,
              onTap: () => context.go('/e/notas'),
            ),
            StatCard(
              label: l10n.dashboardStudentAverage,
              value: (dashState.data['average'] as double? ?? 0.0).toStringAsFixed(1),
              icon: Icons.bar_chart_outlined,
              color: g.primary,
              onTap: () => context.go('/e/notas'),
            ),
            StatCard(
              label: l10n.dashboardAppPendingActivities,
              value: '${dashState.data['pending'] ?? 0}',
              icon: Icons.assignment_late_outlined,
              color: (dashState.data['pending'] as int? ?? 0) > 0
                  ? g.danger
                  : g.mutedForeground,
              onTap: () => context.go('/e/actividades'),
            ),
          ]),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardQuickActions),
        const SizedBox(height: AppSpacing.md),
        QuickTile(
          icon: Icons.grade_outlined,
          label: l10n.dashboardAppEGrades,
          subtitle: l10n.dashboardAppEGradesSub,
          accentColor: g.ring,
          onTap: () => context.go('/e/notas'),
        ),
        QuickTile(
          icon: Icons.assignment_outlined,
          label: l10n.dashboardAppEActivities,
          subtitle: l10n.dashboardAppEActivitiesSub,
          accentColor: g.primary,
          onTap: () => context.go('/e/actividades'),
        ),
        QuickTile(
          icon: Icons.forum_outlined,
          label: l10n.dashboardAppEForum,
          subtitle: l10n.dashboardAppEForumSub,
          accentColor: g.info,
          onTap: () => context.go('/e/foro'),
        ),
        QuickTile(
          icon: Icons.calendar_month_outlined,
          label: l10n.dashboardAppECalendar,
          subtitle: l10n.dashboardAppECalendarSub,
          accentColor: g.mutedForeground,
          onTap: () => context.go('/e/calendario'),
        ),
      ],
    );
  }
}

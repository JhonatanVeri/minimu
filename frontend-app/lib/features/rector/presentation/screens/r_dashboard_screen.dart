// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_dashboard_screen.dart
// Descripción  : Dashboard del rector/admin/director: saludo, métricas clave
//                (docentes, estudiantes, períodos), accesos rápidos. Estados de
//                carga (esqueleto), error con reintento y textos localizados.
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
      emit(_RDashError(friendlyError(e)));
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
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;
    final dashState = context.watch<_RDashCubit>().state;

    return DashboardPage(
      onRefresh: () => context.read<_RDashCubit>().reload(),
      children: [
        WelcomeBanner(
          userName: user?.name ?? '',
          institutionName: inst?.name,
          roleLabel: user == null ? '' : roleLabel(l10n, user.role),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardAppSummary),
        const SizedBox(height: AppSpacing.md),
        if (dashState is _RDashLoading)
          const StatGridSkeleton()
        else if (dashState is _RDashError)
          DashboardErrorCard(
            message: dashState.msg,
            onRetry: () => context.read<_RDashCubit>().reload(),
          )
        else if (dashState is _RDashLoaded)
          StatGrid(children: [
            StatCard(
              label: l10n.dashboardRectorTeachers,
              value: '${dashState.data['staff'] ?? 0}',
              icon: Icons.people_outline,
              color: g.primary,
              onTap: () => context.go('/r/staff'),
            ),
            StatCard(
              label: l10n.dashboardRectorStudents,
              value: '${dashState.data['students'] ?? 0}',
              icon: Icons.school_outlined,
              color: g.ring,
              onTap: () => context.go('/r/estudiantes'),
            ),
            StatCard(
              label: l10n.dashboardAppPeriods,
              value: '${dashState.data['periods'] ?? 0}',
              icon: Icons.calendar_month_outlined,
              color: g.info,
              onTap: () => context.go('/r/academico'),
            ),
            StatCard(
              label: l10n.dashboardAppAnalyticsStat,
              value: l10n.dashboardAppAnalyticsView,
              icon: Icons.bar_chart_outlined,
              color: g.primary,
              onTap: () => context.go('/r/analytics'),
            ),
          ]),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardQuickActions),
        const SizedBox(height: AppSpacing.md),
        QuickTile(
          icon: Icons.people_outline,
          label: l10n.dashboardAppRStaff,
          subtitle: l10n.dashboardAppRStaffSub,
          accentColor: g.primary,
          onTap: () => context.go('/r/staff'),
        ),
        QuickTile(
          icon: Icons.school_outlined,
          label: l10n.dashboardAppRAcademic,
          subtitle: l10n.dashboardAppRAcademicSub,
          accentColor: g.info,
          onTap: () => context.go('/r/academico'),
        ),
        QuickTile(
          icon: Icons.grade_outlined,
          label: l10n.dashboardAppRGrades,
          subtitle: l10n.dashboardAppRGradesSub,
          accentColor: g.ring,
          onTap: () => context.go('/r/notas'),
        ),
        QuickTile(
          icon: Icons.bar_chart_outlined,
          label: l10n.dashboardAppRAnalytics,
          subtitle: l10n.dashboardAppRAnalyticsSub,
          accentColor: g.primary,
          onTap: () => context.go('/r/analytics'),
        ),
        QuickTile(
          icon: Icons.event_outlined,
          label: l10n.dashboardAppRCalendar,
          subtitle: l10n.dashboardAppRCalendarSub,
          accentColor: g.mutedForeground,
          onTap: () => context.go('/r/calendario'),
        ),
      ],
    );
  }
}

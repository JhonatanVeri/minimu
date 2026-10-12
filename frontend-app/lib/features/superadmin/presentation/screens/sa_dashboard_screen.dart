// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_dashboard_screen.dart
// Descripción  : Dashboard del superadmin: métricas globales (instituciones,
//                solicitudes pendientes, usuarios) y accesos de gestión.
//                Esqueleto de carga, error con reintento y textos localizados.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/minimu_shell.dart' show roleLabel;
import '../../../auth/domain/auth_cubit.dart';
import '../../data/sa_repository.dart';

// ── Estado ────────────────────────────────────────────────────────────────────
sealed class _StatsState {}
class _StatsLoading extends _StatsState {}
class _StatsLoaded extends _StatsState {
  final Map<String, int> data;
  _StatsLoaded(this.data);
}
class _StatsError extends _StatsState {
  final String msg;
  _StatsError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _StatsCubit extends Cubit<_StatsState> {
  _StatsCubit() : super(_StatsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final data = await saRepositoryProvider.getDashboardStats();
      emit(_StatsLoaded(data));
    } catch (e) {
      emit(_StatsError(friendlyError(e)));
    }
  }

  Future<void> reload() async { emit(_StatsLoading()); await _load(); }
}

class SaDashboardScreen extends StatelessWidget {
  const SaDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _StatsCubit(),
      child: const _SaDashboardView(),
    );
  }
}

class _SaDashboardView extends StatelessWidget {
  const _SaDashboardView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final stats = context.watch<_StatsCubit>().state;

    return DashboardPage(
      onRefresh: () => context.read<_StatsCubit>().reload(),
      children: [
        WelcomeBanner(
          userName: user?.name ?? '',
          institutionName: l10n.dashboardAdminSubtitle,
          roleLabel: user == null ? '' : roleLabel(l10n, user.role),
        ),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardAppSystemSummary),
        const SizedBox(height: AppSpacing.md),
        if (stats is _StatsLoading)
          const StatGridSkeleton(count: 3)
        else if (stats is _StatsError)
          DashboardErrorCard(
            message: stats.msg,
            onRetry: () => context.read<_StatsCubit>().reload(),
          )
        else if (stats is _StatsLoaded)
          StatGrid(children: [
            StatCard(
              label: l10n.dashboardAppInstitutionsStat,
              value: '${stats.data['institutions'] ?? 0}',
              icon: Icons.business_outlined,
              color: g.primary,
              onTap: () => context.go('/sa/instituciones'),
            ),
            StatCard(
              label: l10n.dashboardAppPendingRequests,
              value: '${stats.data['pending_requests'] ?? 0}',
              icon: Icons.inbox_outlined,
              color: g.ring,
              onTap: () => context.go('/sa/solicitudes'),
            ),
            StatCard(
              label: l10n.dashboardAppRegisteredUsers,
              value: '${stats.data['users'] ?? 0}',
              icon: Icons.people_outline,
              color: g.info,
              onTap: () => context.go('/sa/usuarios'),
            ),
          ]),
        const SizedBox(height: AppSpacing.xl),
        SectionHeader(l10n.dashboardQuickActions),
        const SizedBox(height: AppSpacing.md),
        QuickTile(
          icon: Icons.business_outlined,
          label: l10n.dashboardAppSInstitutions,
          subtitle: l10n.dashboardAppSInstitutionsSub,
          accentColor: g.primary,
          onTap: () => context.go('/sa/instituciones'),
        ),
        QuickTile(
          icon: Icons.inbox_outlined,
          label: l10n.dashboardAppSRequests,
          subtitle: l10n.dashboardAppSRequestsSub,
          accentColor: g.ring,
          onTap: () => context.go('/sa/solicitudes'),
        ),
        QuickTile(
          icon: Icons.people_outline,
          label: l10n.dashboardAppSUsers,
          subtitle: l10n.dashboardAppSUsersSub,
          accentColor: g.info,
          onTap: () => context.go('/sa/usuarios'),
        ),
        QuickTile(
          icon: Icons.settings_outlined,
          label: l10n.dashboardAppSSettings,
          subtitle: l10n.dashboardAppSSettingsSub,
          accentColor: g.mutedForeground,
          onTap: () => context.go('/sa/config'),
        ),
      ],
    );
  }
}

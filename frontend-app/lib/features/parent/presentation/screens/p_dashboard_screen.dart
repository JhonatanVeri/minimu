// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_dashboard_screen.dart
// Descripción  : Dashboard del padre/acudiente: hijos vinculados y accesos
//                rápidos a notas, actividades, calendario y chat. Esqueleto de
//                carga, error con reintento y textos localizados.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
import '../../../../shared/widgets/glass/glass.dart';
import '../../../../shared/widgets/minimu_shell.dart' show roleLabel;
import '../../../auth/domain/auth_provider.dart';
import '../../data/parent_repository.dart';
import 'p_actividades_screen.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _PChildState {}
class _PChildLoading extends _PChildState {}
class _PChildLoaded extends _PChildState {
  final List<ChildInfo> children;
  _PChildLoaded(this.children);
}
class _PChildError extends _PChildState {
  final String msg;
  _PChildError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _PChildCubit extends Cubit<_PChildState> {
  _PChildCubit() : super(_PChildLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final children = await parentRepository.getMyChildren();
      emit(_PChildLoaded(children));
    } catch (e) {
      emit(_PChildError(friendlyError(e)));
    }
  }

  Future<void> reload() async {
    emit(_PChildLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class PDashboardScreen extends StatelessWidget {
  const PDashboardScreen({super.key});

  void _goActividades(BuildContext context, List<ChildInfo> children) {
    if (children.isEmpty) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (BuildContext _) => PActividadesScreen(children: children),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _PChildCubit(),
      child: Builder(builder: (context) {
        final l10n = AppLocalizations.of(context);
        final g = GlassTheme.of(context);
        final authState = context.watch<AuthCubit>().state;
        final user = authState is AuthAuthenticated ? authState.user : null;
        final inst = authState is AuthAuthenticated ? authState.institution : null;
        final childState = context.watch<_PChildCubit>().state;

        return DashboardPage(
          onRefresh: () => context.read<_PChildCubit>().reload(),
          children: [
            WelcomeBanner(
              userName: user?.name ?? '',
              institutionName: inst?.name,
              roleLabel: user == null ? '' : roleLabel(l10n, user.role),
            ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(l10n.dashboardAppMyChildren),
            const SizedBox(height: AppSpacing.md),
            if (childState is _PChildLoading)
              const StatGridSkeleton(count: 2)
            else if (childState is _PChildError)
              DashboardErrorCard(
                message: childState.msg,
                onRetry: () => context.read<_PChildCubit>().reload(),
              )
            else if (childState is _PChildLoaded)
              childState.children.isEmpty
                  ? const _NoChildren()
                  : Column(
                      children: [
                        for (final c in childState.children) _ChildCard(child: c),
                      ],
                    ),
            const SizedBox(height: AppSpacing.xl),
            SectionHeader(l10n.dashboardQuickActions),
            const SizedBox(height: AppSpacing.md),
            QuickTile(
              icon: Icons.grade_outlined,
              label: l10n.dashboardAppPGrades,
              subtitle: l10n.dashboardAppPGradesSub,
              accentColor: g.ring,
              onTap: () => context.go('/p/notas'),
            ),
            QuickTile(
              icon: Icons.assignment_outlined,
              label: l10n.dashboardAppPActivities,
              subtitle: l10n.dashboardAppPActivitiesSub,
              accentColor: g.primary,
              onTap: () {
                final children =
                    childState is _PChildLoaded ? childState.children : <ChildInfo>[];
                _goActividades(context, children);
              },
            ),
            QuickTile(
              icon: Icons.calendar_month_outlined,
              label: l10n.dashboardAppPCalendar,
              subtitle: l10n.dashboardAppPCalendarSub,
              accentColor: g.mutedForeground,
              onTap: () => context.go('/p/calendario'),
            ),
            QuickTile(
              icon: Icons.chat_bubble_outline,
              label: l10n.dashboardAppPChat,
              subtitle: l10n.dashboardAppPChatSub,
              accentColor: g.info,
              onTap: () => context.go('/p/chat'),
            ),
          ],
        );
      }),
    );
  }
}

class _NoChildren extends StatelessWidget {
  const _NoChildren();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    return GlassCard(
      blur: false,
      padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
      child: Column(
        children: [
          Icon(Icons.child_care, size: 52, color: g.mutedForeground),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.shellParentNoChildren,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800, color: g.foreground)),
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.dashboardAppContactAdmin,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: g.mutedForeground, height: 1.4)),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  final ChildInfo child;
  const _ChildCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: GlassCard(
        blur: false,
        radius: AppRadius.md,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: g.accent.withValues(alpha: 0.25),
              child: Text(
                child.name.isNotEmpty ? child.name[0].toUpperCase() : 'H',
                style: TextStyle(color: g.foreground, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(child.name,
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: g.foreground)),
                  Text(child.email,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: g.mutedForeground, fontSize: 12)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(child.gradeName,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: g.foreground)),
                Text(child.groupName,
                    style: TextStyle(fontSize: 11, color: g.mutedForeground)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

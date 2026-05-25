// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_dashboard_screen.dart
// Descripción  : Dashboard principal del superadmin. Muestra estadísticas
//                globales (instituciones, solicitudes pendientes, usuarios) y
//                accesos rápidos a los módulos de gestión global.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, app_theme, dashboard_widgets,
//                auth_cubit, sa_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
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
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return BlocProvider(
      create: (_) => _StatsCubit(),
      child: _SaDashboardView(userName: user?.name ?? 'Administrador'),
    );
  }
}

class _SaDashboardView extends StatelessWidget {
  final String userName;
  const _SaDashboardView({required this.userName});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<_StatsCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () async => context.read<_StatsCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            WelcomeBanner(
              userName:        userName,
              institutionName: 'Panel global del sistema',
              roleLabel:       'SUPERADMIN',
              gradientColors:  const [Color(0xFF312E81), Color(0xFF4338CA)],
            ),
            const SizedBox(height: 24),

            const SectionHeader('Resumen del sistema'),
            const SizedBox(height: 12),

            Builder(builder: (context) {
              if (stats is _StatsLoading) {
                return const Center(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator()));
              }
              if (stats is _StatsError) {
                return DashboardErrorCard(message: stats.msg);
              }
              final data = (stats as _StatsLoaded).data;
              return Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Instituciones',
                      value: '${data['institutions'] ?? 0}',
                      icon:  Icons.business_outlined,
                      color: AppColors.mediumGreen,
                      onTap: () => context.go('/sa/instituciones'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Solicitudes\npendientes',
                      value: '${data['pending_requests'] ?? 0}',
                      icon:  Icons.inbox_outlined,
                      color: AppColors.gold,
                      onTap: () => context.go('/sa/solicitudes'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      label: 'Usuarios\nregistrados',
                      value: '${data['users'] ?? 0}',
                      icon:  Icons.people_outline,
                      color: const Color(0xFF4338CA),
                      onTap: () => context.go('/sa/usuarios'),
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 24),
            const SectionHeader('Acciones rápidas'),
            const SizedBox(height: 12),

            QuickTile(
              icon:        Icons.business_outlined,
              label:       'Instituciones',
              subtitle:    'Gestionar todas las instituciones registradas',
              accentColor: AppColors.mediumGreen,
              onTap:       () => context.go('/sa/instituciones'),
            ),
            QuickTile(
              icon:        Icons.inbox_outlined,
              label:       'Solicitudes',
              subtitle:    'Aprobar o rechazar solicitudes de nuevas instituciones',
              accentColor: AppColors.gold,
              onTap:       () => context.go('/sa/solicitudes'),
            ),
            QuickTile(
              icon:        Icons.people_outline,
              label:       'Usuarios',
              subtitle:    'Ver y crear cuentas de usuario en el sistema',
              accentColor: const Color(0xFF4338CA),
              onTap:       () => context.go('/sa/usuarios'),
            ),
            QuickTile(
              icon:        Icons.settings_outlined,
              label:       'Configuración',
              subtitle:    'Ajustes del sistema y perfil',
              accentColor: AppColors.textMuted,
              onTap:       () => context.go('/sa/config'),
            ),
          ],
        ),
      ),
    );
  }
}

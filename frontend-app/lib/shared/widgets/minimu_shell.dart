// =============================================================================
// Archivo      : lib/shared/widgets/minimu_shell.dart
// Descripción  : Shell de navegación adaptativo compartido por todos los roles.
//                En pantallas ≥ 720 px muestra NavigationRail + Drawer lateral;
//                en móvil usa BottomNavigationBar.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Dependencias : flutter, go_router, app_theme, auth_cubit
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/dio_client.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/domain/auth_cubit.dart';
import 'preferences_button.dart';

// ── Estado del contador de notificaciones ─────────────────────────────────────

sealed class _NotifCountState {}
class _NotifCountLoading extends _NotifCountState {}
class _NotifCountLoaded extends _NotifCountState {
  final int total;
  final int unseen;
  _NotifCountLoaded(this.total, this.unseen);
}

// ── Cubit del contador de notificaciones ──────────────────────────────────────

class _NotifCountCubit extends Cubit<_NotifCountState> {
  _NotifCountCubit() : super(_NotifCountLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await dio.get('/notifications/');
      final list = res.data is List
          ? res.data as List
          : ((res.data as Map)['results'] as List? ?? []);
      final total = list.length;
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getInt('notif_last_seen') ?? 0;
      final unseen = total > seen ? total - seen : 0;
      emit(_NotifCountLoaded(total, unseen));
    } catch (_) {
      emit(_NotifCountLoaded(0, 0));
    }
  }

  Future<void> markSeen() async {
    final current = state;
    if (current is _NotifCountLoaded) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('notif_last_seen', current.total);
    }
    _load();
  }

  Future<void> reload() async {
    emit(_NotifCountLoading());
    await _load();
  }
}

class NavItem {
  final String label;
  final IconData icon;
  final String route;
  const NavItem(this.label, this.icon, this.route);
}

class MiniumShell extends StatelessWidget {
  final Widget child;
  final List<NavItem> items;
  final String title;

  const MiniumShell({
    super.key,
    required this.child,
    required this.items,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;
    final authState = context.watch<AuthCubit>().state;
    final session = authState is AuthAuthenticated ? authState : null;

    return BlocProvider(
      create: (_) => _NotifCountCubit(),
      child: Scaffold(
        backgroundColor: AppColors.bgPage,
        appBar: isWide
            ? null
            : AppBar(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                title: Row(
                  children: [
                    Image.asset('assets/logo.png', height: 26),
                    const SizedBox(width: 10),
                    Text(
                      title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                actions: [
                  const PreferencesButton(),
                  const _NotifBell(),
                  IconButton(
                    icon: const Icon(Icons.logout, size: 20),
                    tooltip: 'Cerrar sesión',
                    onPressed: () => _confirmLogout(context),
                  ),
                ],
              ),
        body: isWide
            ? Row(children: [
                _Sidebar(items: items, session: session),
                Expanded(child: child),
              ])
            : child,
        bottomNavigationBar: isWide ? null : _BottomNav(items: items),
      ),
    );
  }
}

// ── Sidebar ───────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final List<NavItem> items;
  final AuthAuthenticated? session;

  const _Sidebar({required this.items, required this.session});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final inst = session?.institution;
    final user = session?.user;
    final instInit = (inst?.name.isNotEmpty == true)
        ? inst!.name[0].toUpperCase()
        : 'M';

    return Container(
      width: 240,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1A3A0F), Color(0xFF142D0C)],
        ),
      ),
      child: Column(
        children: [
          // ── Logo / institución ────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(18, 28, 18, 18),
            decoration: const BoxDecoration(
              border: Border(
                  bottom: BorderSide(color: Colors.white12, width: 0.5)),
            ),
            child: Column(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.4)),
                  ),
                  child: inst?.logoUrl != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(inst!.logoUrl!,
                              fit: BoxFit.cover))
                      : Center(
                          child: Text(instInit,
                              style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.gold))),
                ),
                const SizedBox(height: 10),
                Text(
                  inst?.name ?? 'MINIMU',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  _roleLabel(user?.role.name),
                  style: TextStyle(
                      color: AppColors.gold.withValues(alpha: 0.8),
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5),
                ),
              ],
            ),
          ),

          // ── Nav items ─────────────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                  child: Text('MENÚ',
                      style: TextStyle(
                          fontSize: 9,
                          color: Colors.white.withValues(alpha: 0.25),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2)),
                ),
                ...items.map((item) {
                  final active = location.startsWith(item.route);
                  return _SidebarItem(
                      item: item, active: active);
                }),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
                  child: Text('ACCESOS',
                      style: TextStyle(
                          fontSize: 9,
                          color: Colors.white.withValues(alpha: 0.25),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2)),
                ),
                _SidebarItem(
                  item: NavItem('Notificaciones',
                      Icons.notifications_outlined,
                      _notifRoute(user?.role.name)),
                  active: location.contains('/notifications'),
                ),
              ],
            ),
          ),

          // ── User footer ───────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 20),
            decoration: const BoxDecoration(
              border: Border(
                  top: BorderSide(color: Colors.white12, width: 0.5)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.gold.withValues(alpha: 0.2),
                  child: Text(
                    user?.name.isNotEmpty == true
                        ? user!.name[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? '',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                            fontSize: 10),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                PreferencesButton(color: Colors.white.withValues(alpha: 0.6)),
                IconButton(
                  icon: Icon(Icons.logout,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.4)),
                  tooltip: 'Cerrar sesión',
                  onPressed: () => _confirmLogout(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _notifRoute(String? role) => switch (role) {
    'superadmin' => '/sa/notifications',
    'rector' || 'admin' || 'director' => '/r/notifications',
    'teacher' => '/t/notifications',
    'student' => '/e/notifications',
    'parent'  => '/p/notifications',
    _ => '/sa/notifications',
  };

  String _roleLabel(String? role) => switch (role) {
        'superadmin' => 'SUPERADMIN',
        'rector'     => 'RECTOR',
        'admin'      => 'ADMINISTRADOR',
        'director'   => 'DIRECTOR',
        'teacher'    => 'DOCENTE',
        'student'    => 'ESTUDIANTE',
        'parent'     => 'ACUDIENTE',
        _            => role?.toUpperCase() ?? '',
      };
}

class _SidebarItem extends StatelessWidget {
  final NavItem item;
  final bool active;

  const _SidebarItem({required this.item, required this.active});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.go(item.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Left accent bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 3,
                height: active ? 20 : 0,
                decoration: BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(width: active ? 10 : 0),
              Icon(
                item.icon,
                size: 18,
                color: active
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.45),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        active ? FontWeight.w700 : FontWeight.w400,
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Logout confirmation ───────────────────────────────────────────────────────

Future<void> _confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Cerrar sesión',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.darkGreen)),
      content: const Text(
          '¿Estás seguro de que deseas cerrar sesión?',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.darkGreen),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    context.read<AuthCubit>().logout();
  }
}

// ── Notification bell with unseen badge ──────────────────────────────────────

class _NotifBell extends StatelessWidget {
  const _NotifBell();

  String _route(String? role) => switch (role) {
        'superadmin' => '/sa/notifications',
        'rector' || 'admin' || 'director' => '/r/notifications',
        'teacher' => '/t/notifications',
        'student' => '/e/notifications',
        'parent' => '/p/notifications',
        _ => '/sa/notifications',
      };

  Future<void> _onTap(BuildContext context) async {
    final cubit = context.read<_NotifCountCubit>();
    await cubit.markSeen();
    if (context.mounted) {
      final role = (context.read<AuthCubit>().state as AuthAuthenticated?)
          ?.user.role.name;
      context.go(_route(role));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_NotifCountCubit>().state;
    final unseen = state is _NotifCountLoaded ? state.unseen : 0;
    return IconButton(
      tooltip: 'Notificaciones',
      onPressed: () => _onTap(context),
      icon: Badge(
        isLabelVisible: unseen > 0,
        label: Text(unseen > 9 ? '9+' : '$unseen',
            style: const TextStyle(fontSize: 10)),
        backgroundColor: const Color(0xFFDC2626),
        child: const Icon(Icons.notifications_outlined, size: 22),
      ),
    );
  }
}

// ── Bottom navigation (mobile) ────────────────────────────────────────────────

class _BottomNav extends StatelessWidget {
  final List<NavItem> items;
  const _BottomNav({required this.items});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex =
        items.indexWhere((i) => location.startsWith(i.route));

    // Limit to 5 items max for bottom nav
    final visible = items.length > 5 ? items.sublist(0, 5) : items;

    return NavigationBar(
      selectedIndex:
          currentIndex < 0 || currentIndex >= visible.length
              ? 0
              : currentIndex,
      onDestinationSelected: (i) => context.go(visible[i].route),
      backgroundColor: Colors.white,
      elevation: 4,
      indicatorColor: AppColors.darkGreen.withValues(alpha: 0.12),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: visible
          .map((item) => NavigationDestination(
                icon: Icon(item.icon, size: 22),
                selectedIcon: Icon(item.icon,
                    size: 22, color: AppColors.darkGreen),
                label: item.label,
              ))
          .toList(),
    );
  }
}

import 'dart:math' as math;
// =============================================================================
// Archivo      : lib/shared/widgets/minimu_shell.dart
// Descripción  : Shell de navegación único (Glass Design Pro) para todos los
//                roles. Escritorio/tablet: barra lateral glass colapsable +
//                cabecera con migas, ajustes, notificaciones y menú de usuario.
//                Móvil: GlassAppBar + GlassBottomNav (4 ítems + "Más" con el
//                resto, para que ninguna sección quede inalcanzable).
// Uso          : MiniumShell(items: const [NavItem('dashboard', Icons.x, '/r/dashboard')], child: child)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/dio_client.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/glass_theme.dart';
import '../../features/auth/domain/auth_cubit.dart';
import '../../features/auth/domain/user_model.dart';
import '../../l10n/app_localizations.dart';
import 'glass/glass.dart';
import 'preferences_button.dart';

// ── Contador de notificaciones ───────────────────────────────────────────────

sealed class _NotifCountState {}

class _NotifCountLoading extends _NotifCountState {}

class _NotifCountLoaded extends _NotifCountState {
  final int total;
  final int unseen;
  _NotifCountLoaded(this.total, this.unseen);
}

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
      emit(_NotifCountLoaded(total, total > seen ? total - seen : 0));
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
}

// ── Navegación ───────────────────────────────────────────────────────────────

/// Un destino del menú. [id] es la clave de traducción (ver [navLabel]).
class NavItem {
  final String id;
  final IconData icon;
  final String route;
  const NavItem(this.id, this.icon, this.route);
}

/// Etiqueta localizada de un [NavItem.id].
String navLabel(AppLocalizations l, String id) => switch (id) {
      'dashboard' => l.navDashboard,
      'home' => l.navHome,
      'students' => l.navStudents,
      'teachers' => l.navTeachers,
      'academic' => l.navAcademic,
      'grades' => l.navGrades,
      'chat' => l.navChat,
      'calendar' => l.navCalendar,
      'settings' => l.navSettings,
      'analytics' => l.navAnalytics,
      'courses' => l.navCourses,
      'activities' => l.navActivities,
      'gradebook' => l.navGradebook,
      'myGrades' => l.navMyGrades,
      'institutions' => l.navInstitutions,
      'requests' => l.navRequests,
      'users' => l.navUsers,
      'staff' => l.navStaff,
      'profile' => l.navProfile,
      'forum' => l.navForum,
      'support' => l.navSupport,
      'more' => l.navMore,
      _ => id,
    };

String roleLabel(AppLocalizations l, UserRole role) => switch (role) {
      UserRole.superadmin => l.rolesSUPERADMIN,
      UserRole.rector => l.rolesRECTOR,
      UserRole.admin => l.rolesADMIN,
      UserRole.director => l.rolesDIRECTOR,
      UserRole.teacher => l.rolesTEACHER,
      UserRole.student => l.rolesSTUDENT,
      UserRole.parent => l.rolesPARENT,
    };

/// Ruta de la pantalla de notificaciones de cada rol.
String notificationsRoute(UserRole? role) => switch (role) {
      UserRole.superadmin => '/sa/notifications',
      UserRole.rector || UserRole.admin || UserRole.director => '/r/notifications',
      UserRole.teacher => '/t/notifications',
      UserRole.student => '/e/notifications',
      UserRole.parent => '/p/notifications',
      null => '/sa/notifications',
    };

/// Índice del ítem activo según la ruta (el de ruta más larga que coincida).
int activeNavIndex(List<NavItem> items, String location) {
  var best = -1;
  for (var i = 0; i < items.length; i++) {
    final r = items[i].route;
    final match = location == r || location.startsWith('$r/');
    if (match && (best < 0 || r.length > items[best].route.length)) best = i;
  }
  return best;
}

const double kWideBreakpoint = 900;
const int kMaxBottomItems = 5;
const _kCollapsedKey = 'sidebar_collapsed';

class MiniumShell extends StatefulWidget {
  final Widget child;
  final List<NavItem> items;

  /// Se conserva por compatibilidad con los shells por rol (ya no se muestra).
  final String title;

  const MiniumShell({
    super.key,
    required this.child,
    required this.items,
    this.title = 'MINIMU',
  });

  @override
  State<MiniumShell> createState() => _MiniumShellState();
}

class _MiniumShellState extends State<MiniumShell> {
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => _collapsed = p.getBool(_kCollapsedKey) ?? false);
    });
  }

  Future<void> _toggle() async {
    setState(() => _collapsed = !_collapsed);
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kCollapsedKey, _collapsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
    final auth = context.watch<AuthCubit>().state;
    final session = auth is AuthAuthenticated ? auth : null;
    final location = GoRouterState.of(context).matchedLocation;
    final activeIndex = activeNavIndex(widget.items, location);
    final sectionLabel =
        activeIndex >= 0 ? navLabel(l10n, widget.items[activeIndex].id) : '';
    final instName = session?.institution?.name ?? 'MINIMU';

    return BlocProvider(
      create: (_) => _NotifCountCubit(),
      child: wide
          ? Scaffold(
              backgroundColor: g.bgBase,
              body: GlassBackground(
                child: SafeArea(
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: _Sidebar(
                          items: widget.items,
                          activeIndex: activeIndex,
                          session: session,
                          collapsed: _collapsed,
                          onToggle: _toggle,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                  0, AppSpacing.md, AppSpacing.md, 0),
                              child: _TopBar(
                                instName: instName,
                                section: sectionLabel,
                                session: session,
                              ),
                            ),
                            Expanded(child: widget.child),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Scaffold(
              backgroundColor: g.bgBase,
              extendBodyBehindAppBar: true,
              appBar: GlassAppBar(
                title: Text(sectionLabel.isEmpty ? instName : sectionLabel),
                actions: [
                  const PreferencesButton(),
                  const _NotifBell(),
                  _UserMenu(session: session),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ),
              body: GlassBackground(
                child: Padding(
                  padding: EdgeInsets.only(
                      top: MediaQuery.paddingOf(context).top + kToolbarHeight),
                  child: widget.child,
                ),
              ),
              bottomNavigationBar: _MobileNav(
                items: widget.items,
                activeIndex: activeIndex,
              ),
            ),
    );
  }
}

// ── Barra lateral (escritorio) ───────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final List<NavItem> items;
  final int activeIndex;
  final AuthAuthenticated? session;
  final bool collapsed;
  final VoidCallback onToggle;

  const _Sidebar({
    required this.items,
    required this.activeIndex,
    required this.session,
    required this.collapsed,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final inst = session?.institution;
    final name = inst?.name ?? 'MINIMU';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'M';
    final role = session?.user.role;

    // Todo sale de `t` (1 abierto, 0 contraído): ancho, textos, giro y brillo
    return TweenAnimationBuilder<double>(
      tween: Tween(end: collapsed ? 0 : 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 240),
      curve: Curves.easeInOut,
      builder: (context, t, _) => _build(context, t, g, l10n, name, initial, inst, role),
    );
  }

  Widget _build(BuildContext context, double t, GlassTheme g, AppLocalizations l10n,
      String name, String initial, dynamic inst, UserRole? role) {
    return SizedBox(
      width: 76 + t * 180,
      child: GlassSurface(
        variant: GlassVariant.strong,
        radius: AppRadius.xl,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const SizedBox(width: 3),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: g.primary,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: inst?.logoUrl != null
                      ? Container(
                          color: Colors.white,
                          child: Image.network(inst!.logoUrl!,
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => Text(initial,
                                  style: TextStyle(
                                      color: g.onPrimary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18))),
                        )
                      : Text(initial,
                          style: TextStyle(
                              color: g.onPrimary,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                ),
                Expanded(
                  child: _Fading(
                    t: t,
                    height: 44,
                    maxWidth: 170,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: g.foreground)),
                        if (role != null)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: g.accent.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(roleLabel(l10n, role),
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: g.foreground)),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (_, i) => _SidebarItem(
                  item: items[i],
                  label: navLabel(l10n, items[i].id),
                  active: i == activeIndex,
                  collapsed: collapsed,
                  t: t,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Tooltip(
              message: collapsed ? l10n.shellExpand : l10n.shellCollapse,
              child: Semantics(
                button: true,
                label: collapsed ? l10n.shellExpand : l10n.shellCollapse,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: onToggle,
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(minHeight: kMinTouchTarget),
                    child: Row(
                      children: [
                        const SizedBox(width: 15),
                        Transform.rotate(
                          angle: collapsed ? -t * math.pi : (1 - t) * math.pi,
                          child: Icon(
                              collapsed
                                  ? Icons.keyboard_double_arrow_right
                                  : Icons.keyboard_double_arrow_left,
                              size: 20,
                              color: g.mutedForeground.withValues(alpha: 1 - t * 0.4)),
                        ),
                        Expanded(
                          child: _Fading(
                            t: t,
                            height: kMinTouchTarget,
                            maxWidth: 190,
                            child: Text(l10n.shellCollapse,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: g.mutedForeground)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Texto que acompaña a un icono: se recorta y se apaga sin desbordar la fila.
class _Fading extends StatelessWidget {
  final double t;
  final double height;
  final double maxWidth;
  final Widget child;
  const _Fading({required this.t, required this.height, required this.maxWidth, required this.child});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        // Del todo contraído el texto ni se construye: no lo lee nadie
        child: t == 0 ? null : ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: maxWidth,
            child: Padding(
              padding: const EdgeInsets.only(left: AppSpacing.md),
              child: Opacity(
                opacity: t,
                child: Align(alignment: Alignment.centerLeft, child: child),
              ),
            ),
          ),
        ),
      );
}

class _SidebarItem extends StatelessWidget {
  final NavItem item;
  final String label;
  final bool active;
  final bool collapsed;
  final double t;

  const _SidebarItem({
    required this.item,
    required this.label,
    required this.active,
    required this.collapsed,
    required this.t,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final tile = Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => context.go(item.route),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kMinTouchTarget),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  height: kMinTouchTarget,
                  decoration: BoxDecoration(
                    color: active
                        ? g.accent.withValues(alpha: 0.20)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 15),
                      // Con el nombre al lado el icono acompaña; solo, va a pleno
                      Icon(item.icon,
                          size: 20,
                          color: (active ? g.ring : g.mutedForeground)
                              .withValues(alpha: 1 - t * (active ? 0.15 : 0.4))),
                      Expanded(
                        child: _Fading(
                          t: t,
                          height: kMinTouchTarget,
                          maxWidth: 190,
                          child: Text(label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight:
                                    active ? FontWeight.w800 : FontWeight.w600,
                                color: active
                                    ? g.foreground
                                    : g.mutedForeground,
                              )),
                        ),
                      ),
                    ],
                  ),
                ),
                if (active)
                  Positioned(
                    left: 0,
                    child: Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: g.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return collapsed ? Tooltip(message: label, child: tile) : tile;
  }
}

// ── Cabecera (escritorio) ────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String instName;
  final String section;
  final AuthAuthenticated? session;

  const _TopBar({
    required this.instName,
    required this.section,
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return GlassSurface(
      variant: GlassVariant.normal,
      radius: AppRadius.lg,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(instName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: g.mutedForeground)),
                    ),
                    if (section.isNotEmpty) ...[
                      Icon(Icons.chevron_right,
                          size: 18, color: g.mutedForeground),
                      Flexible(
                        child: Text(section,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: g.foreground)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const PreferencesButton(),
            const _NotifBell(),
            _UserMenu(session: session, showName: true),
          ],
        ),
      ),
    );
  }
}

// ── Menú de usuario ──────────────────────────────────────────────────────────

class _UserMenu extends StatelessWidget {
  final AuthAuthenticated? session;
  final bool showName;
  const _UserMenu({required this.session, this.showName = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final user = session?.user;
    if (user == null) return const SizedBox.shrink();
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    final role = roleLabel(l10n, user.role);

    return PopupMenuButton<String>(
      tooltip: l10n.shellUserMenu,
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md)),
      color: g.fallback,
      onSelected: (v) {
        if (v == 'logout') _confirmLogout(context);
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name,
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: g.foreground)),
              Text(user.email,
                  style: TextStyle(fontSize: 12, color: g.mutedForeground)),
              const SizedBox(height: 4),
              Text(role,
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: g.mutedForeground)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'logout',
          height: kMinTouchTarget,
          child: Row(
            children: [
              Icon(Icons.logout, size: 18, color: g.danger),
              const SizedBox(width: AppSpacing.md),
              Text(l10n.shellLogout,
                  style: TextStyle(
                      color: g.danger, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kMinTouchTarget),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: g.primary,
                child: Text(initial,
                    style: TextStyle(
                        color: g.onPrimary,
                        fontWeight: FontWeight.w800,
                        fontSize: 14)),
              ),
              if (showName) ...[
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: g.foreground)),
                      Text(role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11, color: g.mutedForeground)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmLogout(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final cubit = context.read<AuthCubit>();
  final ok = await showGlassDialog<bool>(
    context: context,
    title: l10n.shellLogout,
    content: Text(l10n.shellLogoutConfirm),
    actions: [
      Builder(
        builder: (ctx) => TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
      ),
      Builder(
        builder: (ctx) => SizedBox(
          width: 150,
          child: GlassButton(
            label: l10n.shellLogout,
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ),
      ),
    ],
  );
  if (ok == true) cubit.logout();
}

// ── Campana de notificaciones ────────────────────────────────────────────────

class _NotifBell extends StatelessWidget {
  const _NotifBell();

  Future<void> _onTap(BuildContext context) async {
    final cubit = context.read<_NotifCountCubit>();
    final auth = context.read<AuthCubit>().state;
    await cubit.markSeen();
    if (context.mounted) {
      context.go(notificationsRoute(auth is AuthAuthenticated ? auth.user.role : null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final state = context.watch<_NotifCountCubit>().state;
    final unseen = state is _NotifCountLoaded ? state.unseen : 0;
    return IconButton(
      tooltip: unseen > 0
          ? '${l10n.shellNotifications} (${l10n.shellNotificationsNew(unseen)})'
          : l10n.shellNotifications,
      constraints: const BoxConstraints(
          minWidth: kMinTouchTarget, minHeight: kMinTouchTarget),
      onPressed: () => _onTap(context),
      icon: Badge(
        isLabelVisible: unseen > 0,
        label: Text(unseen > 9 ? '9+' : '$unseen',
            style: const TextStyle(fontSize: 10, color: Colors.white)),
        backgroundColor: g.danger,
        child: Icon(Icons.notifications_outlined, size: 22, color: g.foreground),
      ),
    );
  }
}

// ── Navegación inferior (móvil) ──────────────────────────────────────────────

class _MobileNav extends StatelessWidget {
  final List<NavItem> items;
  final int activeIndex;
  const _MobileNav({required this.items, required this.activeIndex});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasMore = items.length > kMaxBottomItems;
    final visible = hasMore ? items.sublist(0, kMaxBottomItems - 1) : items;
    final overflow = hasMore ? items.sublist(kMaxBottomItems - 1) : <NavItem>[];

    final navItems = [
      for (final i in visible)
        GlassNavItem(icon: i.icon, label: navLabel(l10n, i.id)),
      if (hasMore)
        GlassNavItem(icon: Icons.apps_outlined, label: l10n.navMore),
    ];

    var current = activeIndex < 0 ? 0 : activeIndex;
    if (hasMore && current >= visible.length) current = visible.length; // "Más"

    return GlassBottomNav(
      items: navItems,
      currentIndex: current,
      onTap: (i) {
        if (hasMore && i == visible.length) {
          _showMore(context, overflow, activeIndex);
        } else {
          context.go(visible[i].route);
        }
      },
    );
  }

  void _showMore(BuildContext context, List<NavItem> overflow, int activeIndex) {
    final l10n = AppLocalizations.of(context);
    showGlassBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final g = GlassTheme.of(ctx);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.shellMoreSections,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: g.foreground)),
            const SizedBox(height: AppSpacing.md),
            for (final item in overflow)
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () {
                  Navigator.pop(ctx);
                  context.go(item.route);
                },
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(minHeight: kMinTouchTarget + 4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(item.icon, size: 22, color: g.mutedForeground),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Text(navLabel(l10n, item.id),
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: g.foreground)),
                        ),
                        Icon(Icons.chevron_right,
                            size: 20, color: g.mutedForeground),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

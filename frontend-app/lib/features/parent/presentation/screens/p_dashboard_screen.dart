// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_dashboard_screen.dart
// Descripción  : Dashboard principal para el rol padre/acudiente. Muestra el
//                resumen de calificaciones de los hijos registrados y accesos
//                rápidos a notas, actividades y calendario.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, dashboard_widgets, auth_cubit,
//                parent_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart';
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
        final authState = context.watch<AuthCubit>().state;
        final user = authState is AuthAuthenticated ? authState.user : null;
        final inst = authState is AuthAuthenticated ? authState.institution : null;
        final childState = context.watch<_PChildCubit>().state;

        return Scaffold(
          backgroundColor: AppColors.bgPage,
          body: RefreshIndicator(
            onRefresh: () => context.read<_PChildCubit>().reload(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              children: [
                WelcomeBanner(
                  userName:        user?.name ?? '',
                  institutionName: inst?.name,
                  roleLabel:       'ACUDIENTE',
                  gradientColors:  const [Color(0xFF9D174D), Color(0xFFDB2777)],
                ),
                const SizedBox(height: 24),

                const SectionHeader('Mis hijos'),
                const SizedBox(height: 12),

                if (childState is _PChildLoading)
                  const Center(
                      child: Padding(
                          padding: EdgeInsets.all(24),
                          child: CircularProgressIndicator()))
                else if (childState is _PChildError)
                  DashboardErrorCard(message: childState.msg)
                else if (childState is _PChildLoaded)
                  childState.children.isEmpty
                      ? _noChildren()
                      : Column(
                          children: childState.children
                              .map((c) => _ChildCard(child: c))
                              .toList()),

                const SizedBox(height: 24),
                const SectionHeader('Accesos rápidos'),
                const SizedBox(height: 12),

                QuickTile(
                  icon:        Icons.grade_outlined,
                  label:       'Ver calificaciones',
                  subtitle:    'Notas y rendimiento de tus hijos',
                  accentColor: const Color(0xFFDB2777),
                  onTap:       () => context.go('/p/notas'),
                ),
                QuickTile(
                  icon:        Icons.assignment_outlined,
                  label:       'Actividades',
                  subtitle:    'Tareas y evaluaciones de tus hijos',
                  accentColor: const Color(0xFFEC4899),
                  onTap: () {
                    final children = childState is _PChildLoaded ? childState.children : <ChildInfo>[];
                    _goActividades(context, children);
                  },
                ),
                QuickTile(
                  icon:        Icons.calendar_month_outlined,
                  label:       'Calendario escolar',
                  subtitle:    'Eventos, evaluaciones y fechas',
                  accentColor: AppColors.textMuted,
                  onTap:       () => context.go('/p/calendario'),
                ),
                QuickTile(
                  icon:        Icons.chat_bubble_outline,
                  label:       'Chat',
                  subtitle:    'Comunicación con docentes',
                  accentColor: AppColors.mediumGreen,
                  onTap:       () => context.go('/p/chat'),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _noChildren() => Container(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(Icons.child_care, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Sin hijos vinculados',
                style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
            const SizedBox(height: 4),
            const Text(
              'Contacta al administrador para vincular\nla cuenta de tu hijo',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.5),
            ),
          ],
        ),
      );
}

class _ChildCard extends StatelessWidget {
  final ChildInfo child;
  const _ChildCard({required this.child});

  static const _pink = Color(0xFFDB2777);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          backgroundColor: _pink.withAlpha(20),
          child: Text(
            child.name.isNotEmpty ? child.name[0].toUpperCase() : 'H',
            style: const TextStyle(color: _pink, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(child.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text(child.email, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(child.gradeName, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.darkGreen)),
            Text(child.groupName, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

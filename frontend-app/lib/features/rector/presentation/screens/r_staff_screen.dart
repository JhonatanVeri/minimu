// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_staff_screen.dart
// Descripción  : Pantalla de gestión de personal (staff) de la institución.
//                Lista los miembros del staff con búsqueda, permite crear
//                nuevos miembros y activar/desactivar cuentas existentes.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, rector_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/dashboard_widgets.dart' show friendlyError;
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _StaffState {}
class _StaffLoading extends _StaffState {}
class _StaffLoaded extends _StaffState {
  final List<StaffMember> staff;
  _StaffLoaded(this.staff);
}
class _StaffError extends _StaffState {
  final String msg;
  _StaffError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _StaffCubit extends Cubit<_StaffState> {
  final String instId;
  _StaffCubit(this.instId) : super(_StaffLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final staff = await rectorRepository.getStaff(instId);
      emit(_StaffLoaded(staff));
    } catch (e) {
      emit(_StaffError(friendlyError(e)));
    }
  }

  Future<void> reload() async {
    emit(_StaffLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class RStaffScreen extends StatelessWidget {
  const RStaffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)
            ?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _StaffCubit(instId),
      child: const _RStaffView(),
    );
  }
}

class _RStaffView extends StatefulWidget {
  const _RStaffView();

  @override
  State<_RStaffView> createState() => _RStaffViewState();
}

class _RStaffViewState extends State<_RStaffView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _showAddDialog(BuildContext context) {
    final instId = context.read<_StaffCubit>().instId;
    showDialog(
      context: context,
      builder: (_) => _AddStaffDialog(
        institutionId: instId,
        onCreated: () => context.read<_StaffCubit>().reload(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Personal',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Docentes y administrativos',
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _query = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Buscar personal...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 10, horizontal: 14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: Color(0xFFE0E7E0))),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.mediumGreen, width: 2)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<_StaffCubit, _StaffState>(
              builder: (context, state) {
                if (state is _StaffLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is _StaffError) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: _ErrorCard(message: state.msg),
                  );
                }
                final list = (state as _StaffLoaded).staff;
                final filtered = _query.isEmpty
                    ? list
                    : list
                        .where((s) =>
                            s.name.toLowerCase().contains(_query) ||
                            s.email.toLowerCase().contains(_query) ||
                            s.role.toLowerCase().contains(_query))
                        .toList();
                return RefreshIndicator(
                  onRefresh: () => context.read<_StaffCubit>().reload(),
                  child: filtered.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.people_outline,
                                      size: 56,
                                      color: Colors.grey.shade300),
                                  const SizedBox(height: 12),
                                  Text(
                                    _query.isEmpty
                                        ? 'Sin personal registrado'
                                        : 'Sin resultados',
                                    style: const TextStyle(
                                        color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) => _StaffTile(
                            member: filtered[i],
                            onRefresh: () =>
                                context.read<_StaffCubit>().reload(),
                          ),
                        ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Agregar personal'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => _showAddDialog(context),
      ),
    );
  }
}

// ── Add Staff Dialog ──────────────────────────────────────────────────────────
class _AddStaffDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _AddStaffDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = 'TEACHER';
  bool _loading = false;
  String? _error;
  bool _obscure = true;

  static const _roles = [
    ('TEACHER', 'Docente'),
    ('ADMIN', 'Administrador'),
    ('DIRECTOR', 'Director'),
  ];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Agregar personal',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre completo *',
                prefixIcon: Icon(Icons.person_outline, size: 18),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _email,
              decoration: const InputDecoration(
                labelText: 'Correo electrónico *',
                prefixIcon: Icon(Icons.email_outlined, size: 18),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Contraseña inicial *',
                prefixIcon: const Icon(Icons.lock_outline, size: 18),
                suffixIcon: IconButton(
                  icon: Icon(_obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                      size: 18),
                  onPressed: () =>
                      setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _role,
              decoration: const InputDecoration(
                labelText: 'Rol',
                prefixIcon: Icon(Icons.badge_outlined, size: 18),
              ),
              items: _roles
                  .map((r) => DropdownMenuItem(
                      value: r.$1, child: Text(r.$2)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _role = v);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!,
                  style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: AppColors.mediumGreen),
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Agregar'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final pw = _password.text.trim();

    if (name.isEmpty || email.isEmpty || pw.isEmpty) {
      setState(
          () => _error = 'Nombre, correo y contraseña son obligatorios');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createStaff({
        'institution': widget.institutionId,
        'name': name,
        'email': email,
        'password': pw,
        'role': _role,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg;
      if (data is Map) {
        msg = data['error']?.toString() ??
            data['detail']?.toString() ??
            (data['non_field_errors'] as List?)?.first?.toString() ??
            data.values.first.toString();
      } else {
        msg = 'Error al agregar personal (${e.response?.statusCode})';
      }
      setState(() {
        _loading = false;
        _error = msg;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Error inesperado.';
      });
    }
  }
}

// ── Staff Tile ────────────────────────────────────────────────────────────────
class _StaffTile extends StatefulWidget {
  final StaffMember member;
  final VoidCallback onRefresh;
  const _StaffTile({required this.member, required this.onRefresh});

  @override
  State<_StaffTile> createState() => _StaffTileState();
}

class _StaffTileState extends State<_StaffTile> {
  bool _toggling = false;

  Color _roleColor() => switch (widget.member.role.toUpperCase()) {
        'RECTOR' => AppColors.mediumGreen,
        'ADMIN' => const Color(0xFF0891B2),
        'DIRECTOR' => const Color(0xFF7C3AED),
        'TEACHER' => AppColors.gold,
        _ => AppColors.textMuted,
      };

  String _roleLabel() => switch (widget.member.role.toUpperCase()) {
        'RECTOR' => 'Rector',
        'ADMIN' => 'Admin',
        'DIRECTOR' => 'Director',
        'TEACHER' => 'Docente',
        _ => widget.member.role,
      };

  Future<void> _toggle() async {
    setState(() => _toggling = true);
    try {
      await rectorRepository.toggleStaff(
          widget.member.id, !widget.member.isActive);
      widget.onRefresh();
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.member.isActive;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: _roleColor().withAlpha(25),
          child: Text(
            widget.member.name.isNotEmpty
                ? widget.member.name[0].toUpperCase()
                : 'S',
            style: TextStyle(
                color: _roleColor(), fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(widget.member.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(widget.member.email,
            style:
                const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _roleColor().withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _roleLabel(),
                style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _roleColor()),
              ),
            ),
            const SizedBox(width: 4),
            _toggling
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : IconButton(
                    tooltip: active ? 'Desactivar' : 'Activar',
                    icon: Icon(
                      active
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                      color: active
                          ? Colors.orange
                          : AppColors.mediumGreen,
                      size: 22,
                    ),
                    onPressed: _toggle,
                  ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200)),
        child: Text(message,
            style: TextStyle(color: Colors.red.shade700)),
      );
}

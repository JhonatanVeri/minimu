// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_usuarios_screen.dart
// Descripción  : Pantalla de gestión de usuarios del sistema para el superadmin.
//                Lista todos los usuarios con búsqueda y permite crear nuevos
//                usuarios mediante un modal bottom sheet con formulario.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, dio_client
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/dio_client.dart';

// ── Estado ────────────────────────────────────────────────────────────────────
sealed class _UsersState {}
class _UsersLoading extends _UsersState {}
class _UsersLoaded extends _UsersState {
  final List<Map<String, dynamic>> list;
  _UsersLoaded(this.list);
}
class _UsersError extends _UsersState {
  final String msg;
  _UsersError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _UsersCubit extends Cubit<_UsersState> {
  _UsersCubit() : super(_UsersLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final res = await dio.get('/auth/users/');
      final list = res.data is List ? res.data as List : [];
      emit(_UsersLoaded(list.cast<Map<String, dynamic>>()));
    } catch (e) {
      emit(_UsersError(e.toString()));
    }
  }

  Future<void> reload() async { emit(_UsersLoading()); await _load(); }
}

// roles disponibles para crear
const _kRoles = [
  ('SUPERADMIN', 'Superadmin'),
  ('RECTOR',     'Rector'),
  ('ADMIN',      'Admin'),
  ('DIRECTOR',   'Director'),
  ('TEACHER',    'Docente'),
  ('STUDENT',    'Estudiante'),
  ('PARENT',     'Padre/Madre'),
];

class SaUsuariosScreen extends StatefulWidget {
  const SaUsuariosScreen({super.key});

  @override
  State<SaUsuariosScreen> createState() => _SaUsuariosScreenState();
}

class _SaUsuariosScreenState extends State<SaUsuariosScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _UsersCubit(),
      child: _SaUsuariosView(
        search: _search,
        query: _query,
        onQueryChanged: (v) => setState(() => _query = v.toLowerCase()),
      ),
    );
  }
}

class _SaUsuariosView extends StatelessWidget {
  final TextEditingController search;
  final String query;
  final ValueChanged<String> onQueryChanged;

  const _SaUsuariosView({
    required this.search,
    required this.query,
    required this.onQueryChanged,
  });

  void _showCreateUser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateUserSheet(
        onCreated: () => context.read<_UsersCubit>().reload(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_UsersCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateUser(context),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add_outlined),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Usuarios',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.darkGreen,
                                ),
                          ),
                          const Text(
                            'Todos los usuarios del sistema',
                            style: TextStyle(
                                color: AppColors.textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.read<_UsersCubit>().reload(),
                      icon: const Icon(Icons.refresh),
                      color: AppColors.mediumGreen,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: search,
                  onChanged: onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre, correo o rol...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              search.clear();
                              onQueryChanged('');
                            },
                          )
                        : null,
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
            child: Builder(builder: (context) {
              if (state is _UsersLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is _UsersError) {
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: _ErrorCard(message: state.msg),
                );
              }
              final list = (state as _UsersLoaded).list;
              final filtered = query.isEmpty
                  ? list
                  : list.where((u) {
                      final name = (u['name'] ?? '').toString().toLowerCase();
                      final email =
                          (u['email'] ?? '').toString().toLowerCase();
                      final role = (u['role'] ?? '').toString().toLowerCase();
                      return name.contains(query) ||
                          email.contains(query) ||
                          role.contains(query);
                    }).toList();

              return RefreshIndicator(
                onRefresh: () async => context.read<_UsersCubit>().reload(),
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
                                  query.isEmpty
                                      ? 'Sin usuarios registrados'
                                      : 'Sin resultados',
                                  style: const TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) =>
                            _UserTile(user: filtered[i]),
                      ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  final Map<String, dynamic> user;
  const _UserTile({required this.user});

  Color _roleColor(String role) => switch (role.toUpperCase()) {
        'SUPERADMIN' => const Color(0xFF7C3AED),
        'RECTOR' || 'ADMIN' || 'DIRECTOR' => AppColors.mediumGreen,
        'TEACHER' => const Color(0xFF0891B2),
        'STUDENT' => AppColors.gold,
        'PARENT' => const Color(0xFFDB2777),
        _ => AppColors.textMuted,
      };

  String _roleLabel(String role) => switch (role.toUpperCase()) {
        'SUPERADMIN' => 'Superadmin',
        'RECTOR' => 'Rector',
        'ADMIN' => 'Admin',
        'DIRECTOR' => 'Director',
        'TEACHER' => 'Docente',
        'STUDENT' => 'Estudiante',
        'PARENT' => 'Padre/Madre',
        _ => role,
      };

  @override
  Widget build(BuildContext context) {
    final role = (user['role'] ?? '').toString();
    final isActive = user['is_active'] as bool? ?? true;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: _roleColor(role).withAlpha(25),
          child: Text(
            ((user['name'] as String?) ?? 'U').substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: _roleColor(role),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          (user['name'] as String?) ?? 'Sin nombre',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          (user['email'] as String?) ?? '',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _roleColor(role).withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _roleLabel(role),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: _roleColor(role),
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.green.withAlpha(20)
                    : Colors.red.withAlpha(20),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isActive ? 'Activo' : 'Inactivo',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isActive
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Crear usuario ─────────────────────────────────────────────────────────────

class _CreateUserSheet extends StatefulWidget {
  final VoidCallback onCreated;
  const _CreateUserSheet({required this.onCreated});

  @override
  State<_CreateUserSheet> createState() => _CreateUserSheetState();
}

class _CreateUserSheetState extends State<_CreateUserSheet> {
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  String _role     = 'TEACHER';
  bool _obscure    = true;
  bool _loading    = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name  = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass  = _passCtrl.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }
    if (pass.length < 8) {
      setState(() => _error = 'La contraseña debe tener al menos 8 caracteres');
      return;
    }

    setState(() { _loading = true; _error = null; });
    try {
      await dio.post('/auth/users/', data: {
        'name':     name,
        'email':    email,
        'password': pass,
        'role':     _role,
      });
      if (!mounted) return;
      widget.onCreated();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Usuario $name creado correctamente'),
          backgroundColor: AppColors.mediumGreen,
        ),
      );
    } catch (e) {
      final msg = _extractError(e);
      if (mounted) setState(() { _error = msg; _loading = false; });
    }
  }

  String _extractError(Object e) {
    try {
      final data = (e as dynamic).response?.data;
      if (data is Map) {
        final v = data['error'] ?? data['detail'] ?? data.values.first;
        return v.toString();
      }
    } catch (_) {}
    return 'Error al crear el usuario. Intenta de nuevo.';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Nuevo usuario',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700, color: AppColors.darkGreen)),
            const SizedBox(height: 4),
            const Text('Crea una cuenta para cualquier rol del sistema',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 24),

            // Nombre
            _Label('Nombre completo'),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDeco('Ej: Juan Pérez', Icons.person_outline),
            ),
            const SizedBox(height: 16),

            // Correo
            _Label('Correo electrónico'),
            const SizedBox(height: 6),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDeco('correo@institución.edu', Icons.email_outlined),
            ),
            const SizedBox(height: 16),

            // Contraseña
            _Label('Contraseña temporal'),
            const SizedBox(height: 6),
            TextField(
              controller: _passCtrl,
              obscureText: _obscure,
              decoration: _inputDeco('Mínimo 8 caracteres', Icons.lock_outline).copyWith(
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      size: 18, color: AppColors.textMuted),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rol
            _Label('Rol'),
            const SizedBox(height: 6),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE0E7E0)),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _role,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.textMuted),
                  items: _kRoles
                      .map((r) => DropdownMenuItem(
                            value: r.$1,
                            child: Text(r.$2,
                                style: const TextStyle(
                                    fontSize: 14, color: AppColors.darkGreen)),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v!),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Error
            if (_error != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  border: Border.all(color: const Color(0xFFFECACA)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12)),
              ),
              const SizedBox(height: 14),
            ],

            // Botón
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mediumGreen,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('CREAR USUARIO',
                        style: TextStyle(
                            fontWeight: FontWeight.w700, letterSpacing: 0.8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData icon) => InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 18, color: AppColors.textMuted),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E7E0))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.mediumGreen, width: 2)),
        filled: true,
        fillColor: Colors.white,
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.darkGreen));
}

// ── Error card ────────────────────────────────────────────────────────────────

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Text(message, style: TextStyle(color: Colors.red.shade700)),
      );
}

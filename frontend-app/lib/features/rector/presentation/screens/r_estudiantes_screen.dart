// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_estudiantes_screen.dart
// Descripción  : Pantalla de gestión de estudiantes con paginación infinita
//                (20 por página). Permite buscar estudiantes y crear nuevos
//                registros con nombre, email, grupo y contraseña inicial.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, rector_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

const _kPageSize = 20;

class REstudiantesScreen extends StatefulWidget {
  const REstudiantesScreen({super.key});

  @override
  State<REstudiantesScreen> createState() => _REstudiantesScreenState();
}

class _REstudiantesScreenState extends State<REstudiantesScreen> {
  final _search = TextEditingController();
  final _scrollController = ScrollController();

  final _items = <StudentRecord>[];
  int _page = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >
          _scrollController.position.maxScrollExtent - 200) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);
    try {
      final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
      final newItems = await rectorRepository.getStudents(
        instId,
        page: _page,
        pageSize: _kPageSize,
      );
      setState(() {
        _items.addAll(newItems);
        _page++;
        _hasMore = newItems.length == _kPageSize;
      });
    } catch (_) {
      // mantiene _hasMore true para que el usuario pueda reintentar
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _page = 1;
      _hasMore = true;
    });
    await _loadMore();
  }

  List<StudentRecord> get _filtered {
    if (_query.isEmpty) return _items;
    return _items
        .where((s) =>
            s.name.toLowerCase().contains(_query) ||
            s.email.toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Nuevo estudiante'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () async {
          final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
          await showDialog(
            context: context,
            builder: (_) => _CreateStudentDialog(
              institutionId: instId,
              onCreated: _refresh,
            ),
          );
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estudiantes',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                Text('Matrículas activas',
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _query = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Buscar estudiante...',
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
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: _items.isEmpty && _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.school_outlined,
                                  size: 56, color: Colors.grey.shade300),
                              const SizedBox(height: 12),
                              const Text('Sin resultados',
                                  style: TextStyle(
                                      color: AppColors.textMuted)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20),
                          itemCount:
                              filtered.length + (_hasMore ? 1 : 0),
                          itemBuilder: (_, i) {
                            if (i == filtered.length) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                    child: CircularProgressIndicator()),
                              );
                            }
                            return _StudentTile(student: filtered[i]);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  final StudentRecord student;
  const _StudentTile({required this.student});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.gold.withAlpha(30),
          child: Text(
            student.name.isNotEmpty ? student.name[0].toUpperCase() : 'E',
            style: const TextStyle(
                color: AppColors.gold, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(student.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(student.email,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(student.gradeName,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen)),
            Text(student.groupName,
                style:
                    TextStyle(fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }
}

// ── Create Student Dialog ─────────────────────────────────────────────────────

class _CreateStudentDialog extends StatefulWidget {
  final String institutionId;
  final Future<void> Function() onCreated;
  const _CreateStudentDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_CreateStudentDialog> createState() => _CreateStudentDialogState();
}

class _CreateStudentDialogState extends State<_CreateStudentDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _doc = TextEditingController();

  List<Grade> _grades = [];
  List<Group> _groups = [];
  String? _gradeId;
  String? _groupId;
  bool _loading = false;
  bool _initing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _doc.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        rectorRepository.getGrades(widget.institutionId),
        rectorRepository.getGroups(widget.institutionId),
      ]);
      if (!mounted) return;
      final grades = results[0] as List<Grade>;
      final groups = results[1] as List<Group>;
      setState(() {
        _grades = grades;
        _groups = groups;
        _gradeId = grades.isNotEmpty ? grades.first.id : null;
        _groupId = groups.isNotEmpty ? groups.first.id : null;
        _initing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _initing = false);
    }
  }

  List<Group> get _filteredGroups => _gradeId == null
      ? _groups
      : _groups.where((g) => g.gradeId == _gradeId).toList();

  @override
  Widget build(BuildContext context) {
    final filteredGroups = _filteredGroups;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nuevo estudiante',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: _initing
          ? const SizedBox(
              height: 80, child: Center(child: CircularProgressIndicator()))
          : SingleChildScrollView(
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
                    controller: _doc,
                    decoration: const InputDecoration(
                      labelText: 'N° documento (opcional)',
                      prefixIcon: Icon(Icons.badge_outlined, size: 18),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  if (_grades.isEmpty)
                    const Text('Sin grados — crea uno primero',
                        style: TextStyle(color: Colors.orange, fontSize: 12))
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _gradeId,
                      decoration:
                          const InputDecoration(labelText: 'Grado *'),
                      items: _grades
                          .map((g) => DropdownMenuItem(
                              value: g.id,
                              child: Text(g.name,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _gradeId = v;
                            _groupId = null;
                          });
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  if (filteredGroups.isEmpty)
                    const Text('Sin grupos para este grado',
                        style: TextStyle(color: Colors.orange, fontSize: 12))
                  else
                    DropdownButtonFormField<String>(
                      initialValue: filteredGroups.any((g) => g.id == _groupId)
                          ? _groupId
                          : filteredGroups.first.id,
                      decoration:
                          const InputDecoration(labelText: 'Grupo'),
                      items: filteredGroups
                          .map((g) => DropdownMenuItem(
                              value: g.id,
                              child: Text(g.name,
                                  style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _groupId = v),
                    ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(_error!,
                        style: const TextStyle(
                            color: Colors.red, fontSize: 12)),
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
          onPressed: (_loading || _initing) ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty || email.isEmpty || _gradeId == null) {
      setState(
          () => _error = 'Nombre, correo y grado son obligatorios');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createStudent({
        'name': name,
        'email': email,
        if (_doc.text.trim().isNotEmpty) 'document_number': _doc.text.trim(),
        'grade_id': _gradeId,
        if (_groupId != null) 'group_id': _groupId,
        'institution_id': widget.institutionId,
      });
      if (mounted) Navigator.pop(context);
      await widget.onCreated();
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg;
      if (data is Map) {
        msg = data['error']?.toString() ??
            data['detail']?.toString() ??
            data.values.first.toString();
      } else {
        msg = 'Error al crear el estudiante (${e.response?.statusCode})';
      }
      setState(() {
        _loading = false;
        _error = msg;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }
}

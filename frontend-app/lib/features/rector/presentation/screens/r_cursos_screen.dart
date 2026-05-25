// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_cursos_screen.dart
// Descripción  : Pantalla de cursos de la institución para el rector. Lista
//                los cursos con búsqueda y permite crear nuevos cursos
//                asignando materia, grupo, período y docente responsable.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, rector_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _RCursosState {}
class _RCursosLoading extends _RCursosState {}
class _RCursosLoaded extends _RCursosState {
  final List<Map<String, dynamic>> courses;
  _RCursosLoaded(this.courses);
}
class _RCursosError extends _RCursosState {
  final String msg;
  _RCursosError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _RCursosCubit extends Cubit<_RCursosState> {
  final String instId;
  _RCursosCubit(this.instId) : super(_RCursosLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final courses = await rectorRepository.getInstitutionCourses(instId);
      emit(_RCursosLoaded(courses));
    } catch (e) {
      emit(_RCursosError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_RCursosLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class RCursosScreen extends StatelessWidget {
  const RCursosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)
            ?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _RCursosCubit(instId),
      child: const _RCursosView(),
    );
  }
}

class _RCursosView extends StatefulWidget {
  const _RCursosView();

  @override
  State<_RCursosView> createState() => _RCursosViewState();
}

class _RCursosViewState extends State<_RCursosView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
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
                Text('Cursos',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Todos los cursos de la institución',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (v) =>
                      setState(() => _query = v.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Buscar por materia, grado o grupo...',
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
            child: BlocBuilder<_RCursosCubit, _RCursosState>(
              builder: (context, state) {
                if (state is _RCursosLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is _RCursosError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.wifi_off_outlined,
                              size: 48, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text(state.msg,
                              style: TextStyle(
                                  color: Colors.red.shade600,
                                  fontSize: 12),
                              textAlign: TextAlign.center),
                        ],
                      ),
                    ),
                  );
                }
                final courses = (state as _RCursosLoaded).courses;
                final filtered = _query.isEmpty
                    ? courses
                    : courses.where((c) {
                        final subject = (c['subject_name'] ?? '')
                            .toString()
                            .toLowerCase();
                        final grade = (c['grade_name'] ?? '')
                            .toString()
                            .toLowerCase();
                        final group = (c['group_name'] ?? '')
                            .toString()
                            .toLowerCase();
                        final period = (c['period_name'] ?? '')
                            .toString()
                            .toLowerCase();
                        return subject.contains(_query) ||
                            grade.contains(_query) ||
                            group.contains(_query) ||
                            period.contains(_query);
                      }).toList();

                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<_RCursosCubit>().reload(),
                  child: filtered.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 80),
                            Center(
                              child: Column(
                                children: [
                                  Icon(Icons.book_outlined,
                                      size: 56,
                                      color: Colors.grey.shade300),
                                  const SizedBox(height: 12),
                                  Text(
                                    _query.isEmpty
                                        ? 'Sin cursos registrados'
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
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) =>
                              _CursoTile(course: filtered[i]),
                        ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo curso'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () async {
          final instId = context.read<_RCursosCubit>().instId;
          await showDialog<void>(
            context: context,
            builder: (_) => _CreateCourseDialog(
              institutionId: instId,
              onCreated: () => context.read<_RCursosCubit>().reload(),
            ),
          );
        },
      ),
    );
  }
}

// ── Create Course Dialog ──────────────────────────────────────────────────────
class _CreateCourseDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _CreateCourseDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_CreateCourseDialog> createState() => _CreateCourseDialogState();
}

class _CreateCourseDialogState extends State<_CreateCourseDialog> {
  final _subject = TextEditingController();
  final _group = TextEditingController();

  List<AcademicPeriod> _periods = [];
  List<Grade> _grades = [];
  List<StaffMember> _teachers = [];

  String? _periodId;
  String? _gradeId;
  String? _teacherId;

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
    _subject.dispose();
    _group.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        rectorRepository.getPeriods(widget.institutionId),
        rectorRepository.getGrades(widget.institutionId),
        rectorRepository.getStaff(widget.institutionId),
      ]);
      if (!mounted) return;
      setState(() {
        _periods = results[0] as List<AcademicPeriod>;
        _grades = results[1] as List<Grade>;
        _teachers = (results[2] as List<StaffMember>)
            .where((s) => s.role.toUpperCase() == 'TEACHER')
            .toList();
        _periodId = _periods.isNotEmpty ? _periods.first.id : null;
        _gradeId = _grades.isNotEmpty ? _grades.first.id : null;
        _initing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _initing = false);
    }
  }

  Future<void> _submit() async {
    final subj = _subject.text.trim();
    final grp = _group.text.trim();
    if (subj.isEmpty ||
        grp.isEmpty ||
        _periodId == null ||
        _gradeId == null) {
      setState(() => _error =
          'Materia, grupo, grado y período son obligatorios');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createCourse({
        'institution': widget.institutionId,
        'academic_period': _periodId,
        'grade': _gradeId,
        'group_name': grp,
        'subject_name': subj,
        if (_teacherId != null) 'teacher': _teacherId,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nuevo curso',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: _initing
          ? const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator()))
          : SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _subject,
                    decoration: const InputDecoration(
                      labelText: 'Materia *',
                      prefixIcon: Icon(Icons.book_outlined, size: 18),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _group,
                    decoration: const InputDecoration(
                      labelText: 'Grupo *',
                      hintText: 'ej: 6A, 7B',
                      prefixIcon:
                          Icon(Icons.group_outlined, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_periods.isEmpty)
                    const Text('Sin períodos — crea uno primero',
                        style: TextStyle(
                            color: Colors.orange, fontSize: 12))
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _periodId,
                      decoration: const InputDecoration(
                        labelText: 'Período *',
                        prefixIcon: Icon(
                            Icons.calendar_today_outlined,
                            size: 18),
                      ),
                      items: _periods
                          .map((p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name,
                                  style: const TextStyle(
                                      fontSize: 13))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _periodId = v);
                      },
                    ),
                  const SizedBox(height: 12),
                  if (_grades.isEmpty)
                    const Text('Sin grados — crea uno primero',
                        style: TextStyle(
                            color: Colors.orange, fontSize: 12))
                  else
                    DropdownButtonFormField<String>(
                      initialValue: _gradeId,
                      decoration: const InputDecoration(
                        labelText: 'Grado *',
                        prefixIcon:
                            Icon(Icons.school_outlined, size: 18),
                      ),
                      items: _grades
                          .map((g) => DropdownMenuItem(
                              value: g.id,
                              child: Text(g.name,
                                  style: const TextStyle(
                                      fontSize: 13))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _gradeId = v);
                      },
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: _teacherId,
                    decoration: const InputDecoration(
                      labelText: 'Docente (opcional)',
                      prefixIcon:
                          Icon(Icons.person_outline, size: 18),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Sin asignar',
                              style: TextStyle(fontSize: 13))),
                      ..._teachers.map((t) => DropdownMenuItem<String?>(
                          value: t.userId,
                          child: Text(t.name,
                              style:
                                  const TextStyle(fontSize: 13)))),
                    ],
                    onChanged: (v) => setState(() => _teacherId = v),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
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
}

class _CursoTile extends StatelessWidget {
  final Map<String, dynamic> course;
  const _CursoTile({required this.course});

  @override
  Widget build(BuildContext context) {
    final subject = (course['subject_name'] ?? 'Materia') as String;
    final grade = (course['grade_name'] ?? '') as String;
    final group = (course['group_name'] ?? '') as String;
    final period = (course['period_name'] ?? '') as String;
    final teacher = (course['teacher_name'] ?? '') as String;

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
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.book_outlined,
              color: AppColors.mediumGreen, size: 20),
        ),
        title: Text(subject,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (grade.isNotEmpty || group.isNotEmpty)
              Text(
                '$grade · $group'
                    .trim()
                    .replaceAll(RegExp(r'^ · | · $'), ''),
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 12)),
            if (teacher.isNotEmpty)
              Text(teacher,
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
        trailing: period.isNotEmpty
            ? Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.gold.withAlpha(20),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(period,
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.gold)),
              )
            : null,
      ),
    );
  }
}

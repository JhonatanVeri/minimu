// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_cursos_screen.dart
// Descripción  : Pantalla de cursos asignados al docente. Lista los cursos con
//                su grado y grupo, y al tocar uno muestra el detalle con las
//                semanas LMS (habilitar/deshabilitar, crear, eliminar).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, teacher_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/teacher_repository.dart';

// ── Courses state/cubit ───────────────────────────────────────────────────────
sealed class _TCursosState {}
class _TCursosLoading extends _TCursosState {}
class _TCursosLoaded extends _TCursosState {
  final List<Course> courses;
  _TCursosLoaded(this.courses);
}
class _TCursosError extends _TCursosState {
  final String msg;
  _TCursosError(this.msg);
}

class _TCursosCubit extends Cubit<_TCursosState> {
  final String instId;
  final String userId;
  _TCursosCubit(this.instId, this.userId) : super(_TCursosLoading()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final courses = await teacherRepository.getMyCourses(instId, userId);
      emit(_TCursosLoaded(courses));
    } catch (e) {
      emit(_TCursosError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_TCursosLoading());
    await _load();
  }
}

// ── Weeks state/cubit ─────────────────────────────────────────────────────────
sealed class _WeeksState {}
class _WeeksLoading extends _WeeksState {}
class _WeeksLoaded extends _WeeksState {
  final List<CourseWeek> weeks;
  _WeeksLoaded(this.weeks);
}
class _WeeksError extends _WeeksState {
  final String msg;
  _WeeksError(this.msg);
}

class _WeeksCubit extends Cubit<_WeeksState> {
  final String courseId;
  _WeeksCubit(this.courseId) : super(_WeeksLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final weeks = await teacherRepository.getCourseWeeks(courseId);
      emit(_WeeksLoaded(weeks));
    } catch (e) {
      emit(_WeeksError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_WeeksLoading());
    await _load();
  }
}

// ── Main list screen ──────────────────────────────────────────────────────────
class TCursosScreen extends StatelessWidget {
  const TCursosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState =
        context.read<AuthCubit>().state as AuthAuthenticated?;
    final instId = authState?.institutionId ?? '';
    final userId = authState?.user.id ?? '';
    return BlocProvider(
      create: (_) => _TCursosCubit(instId, userId),
      child: const _TCursosView(),
    );
  }
}

class _TCursosView extends StatelessWidget {
  const _TCursosView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: BlocBuilder<_TCursosCubit, _TCursosState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () => context.read<_TCursosCubit>().reload(),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Mis cursos',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Cursos asignados este período',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 20),
                if (state is _TCursosLoading)
                  const Center(child: CircularProgressIndicator())
                else if (state is _TCursosError)
                  Text(state.msg,
                      style:
                          TextStyle(color: Colors.red.shade600))
                else if (state is _TCursosLoaded)
                  state.courses.isEmpty
                      ? _empty()
                      : Column(
                          children: state.courses
                              .map((c) => _CourseTile(course: c))
                              .toList()),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _empty() => Center(
        child: Column(
          children: [
            const SizedBox(height: 48),
            Icon(Icons.book_outlined,
                size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Sin cursos asignados',
                style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      );
}

class _CourseTile extends StatelessWidget {
  final Course course;
  const _CourseTile({required this.course});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
              color: const Color(0xFF0891B2).withAlpha(20),
              borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.book_outlined,
              color: Color(0xFF0891B2), size: 20),
        ),
        title: Text(course.subjectName,
            style: const TextStyle(
                fontWeight: FontWeight.w700, fontSize: 14)),
        subtitle: Text('${course.gradeName} · ${course.groupName}',
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.mediumGreen.withAlpha(20),
                  borderRadius: BorderRadius.circular(20)),
              child: Text(course.periodName,
                  style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.mediumGreen,
                      fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right,
                color: AppColors.textMuted, size: 18),
          ],
        ),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => _CourseDetailPage(course: course))),
      ),
    );
  }
}

// ── Course detail page ────────────────────────────────────────────────────────
class _CourseDetailPage extends StatefulWidget {
  final Course course;
  const _CourseDetailPage({required this.course});

  @override
  State<_CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<_CourseDetailPage> {
  late final _WeeksCubit _weeksCubit;

  @override
  void initState() {
    super.initState();
    _weeksCubit = _WeeksCubit(widget.course.id);
  }

  @override
  void dispose() {
    _weeksCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _weeksCubit,
      child: Scaffold(
        backgroundColor: AppColors.bgPage,
        appBar: AppBar(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: Colors.white,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.course.subjectName,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              Text(
                  '${widget.course.gradeName} · ${widget.course.groupName}',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFFB0C4B0))),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(widget.course.periodName,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.white70)),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: BlocBuilder<_WeeksCubit, _WeeksState>(
          builder: (context, state) {
            final weeks =
                state is _WeeksLoaded ? state.weeks : <CourseWeek>[];
            final nextNum = weeks.isEmpty
                ? 1
                : weeks
                        .map((w) => w.weekNumber)
                        .reduce((a, b) => a > b ? a : b) +
                    1;
            return FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Nueva semana'),
              backgroundColor: AppColors.mediumGreen,
              foregroundColor: Colors.white,
              onPressed: () async {
                await showDialog<void>(
                  context: context,
                  builder: (_) => _WeekDialog(
                    course: widget.course,
                    suggestedWeekNumber: nextNum,
                    onSaved: () => _weeksCubit.reload(),
                  ),
                );
              },
            );
          },
        ),
        body: BlocBuilder<_WeeksCubit, _WeeksState>(
          builder: (context, state) {
            if (state is _WeeksLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is _WeeksError) {
              return Center(
                  child: Text(state.msg,
                      style:
                          TextStyle(color: Colors.red.shade600)));
            }
            final weeks = (state as _WeeksLoaded).weeks;
            if (weeks.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_view_week_outlined,
                        size: 56, color: Colors.grey.shade300),
                    const SizedBox(height: 12),
                    const Text('Sin semanas creadas',
                        style:
                            TextStyle(color: AppColors.textMuted)),
                    const SizedBox(height: 6),
                    const Text('Toca "+ Nueva semana" para comenzar',
                        style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 12)),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => _weeksCubit.reload(),
              child: ListView.builder(
                padding:
                    const EdgeInsets.fromLTRB(20, 20, 20, 100),
                itemCount: weeks.length,
                itemBuilder: (_, i) => _WeekCard(
                  week: weeks[i],
                  course: widget.course,
                  onChanged: () => _weeksCubit.reload(),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Week card ─────────────────────────────────────────────────────────────────
class _WeekCard extends StatefulWidget {
  final CourseWeek week;
  final Course course;
  final VoidCallback onChanged;
  const _WeekCard(
      {required this.week, required this.course, required this.onChanged});

  @override
  State<_WeekCard> createState() => _WeekCardState();
}

class _WeekCardState extends State<_WeekCard> {
  bool _toggling = false;

  Future<void> _toggle() async {
    if (_toggling) return;
    setState(() => _toggling = true);
    try {
      await teacherRepository.updateCourseWeek(
          widget.week.id, {'is_enabled': !widget.week.isEnabled});
      widget.onChanged();
    } catch (_) {
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar semana',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.darkGreen)),
        content: Text(
            '¿Eliminar "Semana ${widget.week.weekNumber}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    try {
      await teacherRepository.deleteCourseWeek(widget.week.id);
      widget.onChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('No se pudo eliminar: $e'),
              backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.week;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: w.isEnabled
                ? AppColors.mediumGreen.withAlpha(80)
                : const Color(0xFFE5EDE5)),
        boxShadow: w.isEnabled
            ? [
                BoxShadow(
                    color: AppColors.mediumGreen.withAlpha(20),
                    blurRadius: 6,
                    offset: const Offset(0, 2))
              ]
            : null,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: w.isEnabled
                    ? AppColors.mediumGreen.withAlpha(20)
                    : Colors.grey.withAlpha(20),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text('${w.weekNumber}',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: w.isEnabled
                            ? AppColors.mediumGreen
                            : AppColors.textMuted)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.title?.isNotEmpty == true
                        ? w.title!
                        : 'Semana ${w.weekNumber}',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: w.isEnabled
                            ? AppColors.darkGreen
                            : AppColors.textMuted),
                  ),
                  if (w.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(w.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted)),
                  ],
                  const SizedBox(height: 4),
                  _StatusChip(isEnabled: w.isEnabled),
                ],
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _toggling
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2))
                    : Switch(
                        value: w.isEnabled,
                        onChanged: (_) => _toggle(),
                        activeThumbColor: AppColors.mediumGreen,
                        materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                      ),
                IconButton(
                  icon: const Icon(Icons.delete_outline,
                      size: 18, color: Colors.red),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                      minWidth: 32, minHeight: 32),
                  onPressed: _delete,
                  tooltip: 'Eliminar',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isEnabled;
  const _StatusChip({required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: isEnabled
            ? AppColors.mediumGreen.withAlpha(20)
            : Colors.grey.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isEnabled ? 'Habilitada' : 'Deshabilitada',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isEnabled ? AppColors.mediumGreen : AppColors.textMuted,
        ),
      ),
    );
  }
}

// ── Week create/edit dialog ───────────────────────────────────────────────────
class _WeekDialog extends StatefulWidget {
  final Course course;
  final int suggestedWeekNumber;
  final VoidCallback onSaved;

  const _WeekDialog({
    required this.course,
    required this.suggestedWeekNumber,
    required this.onSaved,
  });

  @override
  State<_WeekDialog> createState() => _WeekDialogState();
}

class _WeekDialogState extends State<_WeekDialog> {
  late final TextEditingController _weekNum;
  final _title = TextEditingController();
  final _desc = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _weekNum = TextEditingController(
        text: widget.suggestedWeekNumber.toString());
  }

  @override
  void dispose() {
    _weekNum.dispose();
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final num = int.tryParse(_weekNum.text.trim());
    if (num == null || num < 1) {
      setState(() => _error = 'Número de semana inválido');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = {
        'course': widget.course.id,
        'institution': widget.course.institutionId,
        'week_number': num,
        if (_title.text.trim().isNotEmpty) 'title': _title.text.trim(),
        if (_desc.text.trim().isNotEmpty)
          'description': _desc.text.trim(),
      };
      await teacherRepository.createCourseWeek(data);
      if (mounted) Navigator.pop(context);
      widget.onSaved();
    } on DioException catch (e) {
      final body = e.response?.data;
      String msg;
      if (body is Map) {
        msg = body['error']?.toString() ??
            body['week_number']?.toString() ??
            body['detail']?.toString() ??
            body.values.first.toString();
      } else {
        msg = 'Error al guardar (${e.response?.statusCode})';
      }
      if (mounted) setState(() { _loading = false; _error = msg; });
    } catch (e) {
      if (mounted) {
        setState(() { _loading = false; _error = e.toString(); });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nueva semana',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _weekNum,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Número de semana *',
                prefixIcon: Icon(Icons.numbers, size: 18),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Título (opcional)',
                prefixIcon: Icon(Icons.title, size: 18),
              ),
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                prefixIcon: Icon(Icons.notes, size: 18),
              ),
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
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
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Crear',
                  style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}

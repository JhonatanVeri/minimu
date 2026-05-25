// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_calificaciones_screen.dart
// Descripción  : Pantalla de calificaciones del docente. Permite seleccionar
//                un curso, ver el listado de estudiantes con su promedio y
//                registrar o editar calificaciones mediante un diálogo modal.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, rector_repository,
//                teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../rector/data/rector_repository.dart';
import '../../data/teacher_repository.dart';

class TCalificacionesScreen extends StatefulWidget {
  const TCalificacionesScreen({super.key});

  @override
  State<TCalificacionesScreen> createState() => _TCalificacionesScreenState();
}

class _TCalificacionesScreenState extends State<TCalificacionesScreen> {
  List<Course> _courses = [];
  List<StudentRecord> _students = [];
  List<GradeRecord> _grades = [];
  Course? _selectedCourse;
  bool _loadingCourses = true;
  bool _loadingData = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    final authState = context.read<AuthCubit>().state as AuthAuthenticated?;
    final instId = authState?.institutionId ?? '';
    final userId = authState?.user.id ?? '';
    try {
      final courses = await teacherRepository.getMyCourses(instId, userId);
      if (!mounted) return;
      setState(() {
        _courses = courses;
        _loadingCourses = false;
      });
      if (courses.isNotEmpty) _selectCourse(courses.first);
    } catch (_) {
      if (mounted) setState(() => _loadingCourses = false);
    }
  }

  Future<void> _selectCourse(Course course) async {
    setState(() {
      _selectedCourse = course;
      _loadingData = true;
      _students = [];
      _grades = [];
    });
    try {
      final results = await Future.wait([
        teacherRepository.getCourseStudents(course.id),
        teacherRepository.getGrades(course.id),
      ]);
      if (!mounted) return;
      setState(() {
        _students = results[0] as List<StudentRecord>;
        _grades = results[1] as List<GradeRecord>;
        _loadingData = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingData = false);
    }
  }

  double? _avgFor(String studentId) {
    final recs = _grades.where((g) => g.studentId == studentId).toList();
    if (recs.isEmpty) return null;
    return recs.map((g) => g.score).reduce((a, b) => a + b) / recs.length;
  }

  Color _scoreColor(double? score) {
    if (score == null) return AppColors.textMuted;
    if (score >= 4.0) return const Color(0xFF16A34A);
    if (score >= 3.0) return AppColors.gold;
    return const Color(0xFFDC2626);
  }

  void _showGradeDialog(StudentRecord student) {
    final scoreCtrl = TextEditingController(
        text: _avgFor(student.userId)?.toStringAsFixed(1) ?? '');
    final notesCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(student.name,
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: AppColors.darkGreen)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: scoreCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Nota (0.0 – 5.0)',
                labelStyle: const TextStyle(
                    color: AppColors.textMuted, fontSize: 13),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: AppColors.darkGreen)),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Observaciones (opcional)',
                labelStyle: const TextStyle(
                    color: AppColors.textMuted, fontSize: 13),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: AppColors.darkGreen)),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.gold),
            onPressed: () async {
              final score = double.tryParse(scoreCtrl.text);
              final course = _selectedCourse;
              if (score == null || score < 0 || score > 5.0 || course == null) {
                return;
              }
              try {
                await teacherRepository.createOrUpdateGrade({
                  'course': course.id,
                  'student': student.userId,
                  'academic_period': course.periodId,
                  'institution': course.institutionId,
                  'score': score,
                  if (notesCtrl.text.isNotEmpty)
                    'notes': notesCtrl.text.trim(),
                });
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) _selectCourse(course);
              } catch (_) {}
            },
            child: const Text('Guardar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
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
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calificaciones',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Registro de notas por curso',
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                if (_loadingCourses)
                  const LinearProgressIndicator(color: AppColors.gold)
                else if (_courses.isNotEmpty)
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _courses.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: 8),
                      itemBuilder: (_, i) {
                        final c = _courses[i];
                        final sel = c.id == _selectedCourse?.id;
                        return ChoiceChip(
                          label: Text(
                              '${c.subjectName} · ${c.groupName}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: sel
                                      ? Colors.white
                                      : AppColors.darkGreen)),
                          selected: sel,
                          selectedColor: AppColors.gold,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                              color: sel
                                  ? AppColors.gold
                                  : const Color(0xFFD0DDD0)),
                          onSelected: (_) => _selectCourse(c),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Expanded(
            child: _loadingData
                ? const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.gold))
                : _students.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.grade_outlined,
                                size: 56,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text(
                              _courses.isEmpty
                                  ? 'No tienes cursos asignados'
                                  : 'Sin estudiantes en este curso',
                              style: const TextStyle(
                                  color: AppColors.textMuted),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: _students.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final s = _students[i];
                          final score = _avgFor(s.userId);
                          return InkWell(
                            onTap: () => _showGradeDialog(s),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius:
                                    BorderRadius.circular(14),
                                border: Border.all(
                                    color:
                                        const Color(0xFFE5EDE5)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.gold
                                        .withValues(alpha: 0.15),
                                    child: Text(
                                      s.name.isNotEmpty
                                          ? s.name[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                          color: AppColors.gold,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(s.name,
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.w700,
                                                fontSize: 14,
                                                color:
                                                    AppColors.darkGreen)),
                                        Text(
                                            '${s.gradeName} · ${s.groupName}',
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.textMuted)),
                                      ],
                                    ),
                                  ),
                                  score == null
                                      ? const Text('—',
                                          style: TextStyle(
                                              color:
                                                  AppColors.textMuted,
                                              fontSize: 20,
                                              fontWeight:
                                                  FontWeight.bold))
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              score.toStringAsFixed(1),
                                              style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight:
                                                      FontWeight.bold,
                                                  color: _scoreColor(
                                                      score)),
                                            ),
                                            Text(
                                              score >= 3.0
                                                  ? 'Aprobó'
                                                  : 'Reprobó',
                                              style: TextStyle(
                                                  fontSize: 10,
                                                  color:
                                                      _scoreColor(score)),
                                            ),
                                          ],
                                        ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.edit_outlined,
                                      size: 16,
                                      color: AppColors.textMuted),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

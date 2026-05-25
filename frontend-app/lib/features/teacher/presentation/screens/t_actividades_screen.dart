// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_actividades_screen.dart
// Descripción  : Pantalla de actividades LMS del docente. Permite seleccionar
//                un curso, ver sus actividades (TASK/FORM/PDF/FORUM), crear
//                nuevas actividades y ver/calificar las entregas de cada una.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, teacher_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/teacher_repository.dart';

class TActividadesScreen extends StatefulWidget {
  const TActividadesScreen({super.key});

  @override
  State<TActividadesScreen> createState() => _TActividadesScreenState();
}

class _TActividadesScreenState extends State<TActividadesScreen> {
  List<Course> _courses = [];
  List<Activity> _activities = [];
  String? _selectedCourseId;
  bool _loadingCourses = true;
  bool _loadingActivities = false;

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
      if (courses.isNotEmpty) _loadActivities(courses.first.id, select: true);
    } catch (_) {
      if (mounted) setState(() => _loadingCourses = false);
    }
  }

  Future<void> _loadActivities(String courseId,
      {bool select = false}) async {
    setState(() {
      if (select) _selectedCourseId = courseId;
      _loadingActivities = true;
    });
    try {
      final acts = await teacherRepository.getActivities(courseId);
      if (mounted) {
        setState(() {
          _activities = acts;
          _loadingActivities = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingActivities = false);
    }
  }

  Future<void> _confirmDelete(Activity act) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Eliminar actividad',
            style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.darkGreen)),
        content: Text('¿Eliminar "${act.title}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (ok == true && _selectedCourseId != null) {
      try {
        await teacherRepository.deleteActivity(act.id);
        _loadActivities(_selectedCourseId!);
      } catch (_) {}
    }
  }

  void _showCreateDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl  = TextEditingController();
    DateTime? closesAt;
    String actType  = 'TASK';
    bool saving     = false;
    String? dlgError;

    const types = [
      ('TASK',  'Tarea',      Icons.assignment_outlined),
      ('FORM',  'Formulario', Icons.quiz_outlined),
      ('PDF',   'PDF / Recurso', Icons.picture_as_pdf_outlined),
      ('FORUM', 'Foro',       Icons.forum_outlined),
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nueva actividad',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Field(ctrl: titleCtrl, label: 'Título *'),
                const SizedBox(height: 12),
                _Field(
                    ctrl: descCtrl,
                    label: 'Instrucciones (opcional)',
                    maxLines: 3),
                const SizedBox(height: 14),
                const Text('Tipo de actividad',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: types.map((t) {
                    final selected = actType == t.$1;
                    return ChoiceChip(
                      avatar: Icon(t.$3,
                          size: 14,
                          color: selected
                              ? Colors.white
                              : AppColors.darkGreen),
                      label: Text(t.$2,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.darkGreen)),
                      selected: selected,
                      selectedColor: const Color(0xFF0891B2),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                          color: selected
                              ? const Color(0xFF0891B2)
                              : const Color(0xFFD0DDD0)),
                      onSelected: (_) => setDlg(() => actType = t.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined,
                        size: 16),
                    label: Text(closesAt == null
                        ? 'Fecha límite (opcional)'
                        : '${closesAt!.day}/${closesAt!.month}/${closesAt!.year}'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.darkGreen,
                      side: const BorderSide(color: Color(0xFFD0DDD0)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: DateTime.now()
                            .add(const Duration(days: 7)),
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setDlg(() => closesAt = picked);
                    },
                  ),
                ),
                if (dlgError != null) ...[
                  const SizedBox(height: 10),
                  Text(dlgError!,
                      style: const TextStyle(
                          color: Colors.red, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0891B2)),
              onPressed: saving
                  ? null
                  : () async {
                      if (titleCtrl.text.trim().isEmpty ||
                          _selectedCourseId == null) {
                        return;
                      }
                      setDlg(() { saving = true; dlgError = null; });
                      final now = DateTime.now().toUtc().toIso8601String();
                      final deadline = closesAt != null
                          ? DateTime(closesAt!.year, closesAt!.month,
                                  closesAt!.day, 23, 59)
                              .toUtc()
                              .toIso8601String()
                          : DateTime.now()
                              .add(const Duration(days: 365))
                              .toUtc()
                              .toIso8601String();
                      final institutionId =
                          (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
                      try {
                        await teacherRepository.createActivity({
                          'title':        titleCtrl.text.trim(),
                          if (descCtrl.text.isNotEmpty)
                            'instructions': descCtrl.text.trim(),
                          'course':       _selectedCourseId,
                          'institution':  institutionId,
                          'type':         actType,
                          'opens_at':     now,
                          'closes_at':    deadline,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) _loadActivities(_selectedCourseId!);
                      } on DioException catch (e) {
                        final data = e.response?.data;
                        String msg;
                        if (data is Map) {
                          msg = data['error']?.toString()
                              ?? data['detail']?.toString()
                              ?? (data['non_field_errors'] as List?)?.first?.toString()
                              ?? data.values.first.toString();
                        } else {
                          msg = 'Error al crear la actividad (${e.response?.statusCode})';
                        }
                        setDlg(() { saving = false; dlgError = msg; });
                      } catch (e) {
                        setDlg(() { saving = false; dlgError = e.toString(); });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Crear'),
            ),
          ],
        ),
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
                Text('Actividades',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Tareas y evaluaciones por curso',
                    style: TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
                if (_loadingCourses)
                  const LinearProgressIndicator(
                      color: Color(0xFF0891B2))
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
                        final sel = c.id == _selectedCourseId;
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
                          selectedColor: const Color(0xFF0891B2),
                          backgroundColor: Colors.white,
                          side: BorderSide(
                              color: sel
                                  ? const Color(0xFF0891B2)
                                  : const Color(0xFFD0DDD0)),
                          onSelected: (_) =>
                              _loadActivities(c.id, select: true),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          Expanded(
            child: _loadingActivities
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFF0891B2)))
                : _activities.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.assignment_outlined,
                                size: 56,
                                color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            Text(
                              _courses.isEmpty
                                  ? 'No tienes cursos asignados'
                                  : 'Sin actividades en este curso',
                              style: const TextStyle(
                                  color: AppColors.textMuted),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding:
                            const EdgeInsets.fromLTRB(20, 0, 20, 80),
                        itemCount: _activities.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final act = _activities[i];
                          return _ActivityCard(
                            activity: act,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => _SubmissionsPage(
                                    activity: act),
                              ),
                            ),
                            onDelete: () => _confirmDelete(act),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: _courses.isEmpty
          ? null
          : FloatingActionButton(
              onPressed: _showCreateDialog,
              backgroundColor: const Color(0xFF0891B2),
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }
}

// ── Activity card ─────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _ActivityCard({
    required this.activity,
    required this.onTap,
    required this.onDelete,
  });

  static IconData _typeIcon(String type) => switch (type) {
    'FORM'  => Icons.quiz_outlined,
    'PDF'   => Icons.picture_as_pdf_outlined,
    'FORUM' => Icons.forum_outlined,
    _       => Icons.assignment_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5EDE5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF0891B2).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_typeIcon(activity.type),
                  color: const Color(0xFF0891B2), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: AppColors.darkGreen)),
                  if (activity.description != null &&
                      activity.description!.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(activity.description!,
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0891B2).withAlpha(18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          switch (activity.type) {
                            'FORM'  => 'Formulario',
                            'PDF'   => 'PDF',
                            'FORUM' => 'Foro',
                            _       => 'Tarea',
                          },
                          style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0891B2)),
                        ),
                      ),
                      if (activity.dueDate != null)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.calendar_today_outlined,
                              size: 11, color: AppColors.textMuted),
                          const SizedBox(width: 3),
                          Text(
                            activity.dueDate!.length >= 10
                                ? activity.dueDate!.substring(0, 10)
                                : activity.dueDate!,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.textMuted)),
                        ]),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.textMuted),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: onDelete,
                  child: const Icon(Icons.delete_outline,
                      size: 18, color: Color(0xFFDC2626)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Submissions page ──────────────────────────────────────────────────────────

class _SubmissionsPage extends StatefulWidget {
  final Activity activity;
  const _SubmissionsPage({required this.activity});

  @override
  State<_SubmissionsPage> createState() => _SubmissionsPageState();
}

class _SubmissionsPageState extends State<_SubmissionsPage> {
  List<Submission> _submissions = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final subs =
          await teacherRepository.getSubmissions(widget.activity.id);
      if (mounted) setState(() { _submissions = subs; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _showGradeDialog(Submission sub) {
    final scoreCtrl = TextEditingController(
        text: sub.score?.toStringAsFixed(1) ?? '');
    final feedbackCtrl =
        TextEditingController(text: sub.feedback ?? '');
    bool saving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: Text(sub.studentName,
              style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.darkGreen)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(sub.content,
                    style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.darkGreen)),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: scoreCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                    decimal: true),
                decoration: InputDecoration(
                  labelText:
                      'Nota (0 – ${widget.activity.maxScore})',
                  labelStyle: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: AppColors.mediumGreen)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: feedbackCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Retroalimentación (opcional)',
                  labelStyle: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: AppColors.mediumGreen)),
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
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.mediumGreen),
              onPressed: saving
                  ? null
                  : () async {
                      final score =
                          double.tryParse(scoreCtrl.text.trim());
                      if (score == null ||
                          score < 0 ||
                          score > widget.activity.maxScore) {
                        return;
                      }
                      setDlg(() => saving = true);
                      try {
                        await teacherRepository.gradeSubmission(
                          sub.id,
                          score,
                          feedback: feedbackCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        _load();
                      } catch (_) {
                        setDlg(() => saving = false);
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Calificar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final submitted = _submissions.length;
    final graded =
        _submissions.where((s) => s.isGraded).length;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading:
            const BackButton(color: AppColors.darkGreen),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.activity.title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen)),
            Text('Máx: ${widget.activity.maxScore}',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted)),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!,
                          style: TextStyle(
                              color: Colors.red.shade600)),
                      const SizedBox(height: 12),
                      FilledButton(
                          onPressed: _load,
                          child:
                              const Text('Reintentar')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Stats
                      Row(
                        children: [
                          _StatPill(
                              label: 'Entregadas',
                              value: '$submitted',
                              color: const Color(0xFF0891B2)),
                          const SizedBox(width: 10),
                          _StatPill(
                              label: 'Calificadas',
                              value: '$graded',
                              color: AppColors.mediumGreen),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (_submissions.isEmpty)
                        Center(
                          child: Column(
                            children: [
                              const SizedBox(height: 32),
                              Icon(Icons.inbox_outlined,
                                  size: 56,
                                  color:
                                      Colors.grey.shade300),
                              const SizedBox(height: 12),
                              const Text(
                                'Sin entregas aún',
                                style: TextStyle(
                                    color:
                                        AppColors.textMuted),
                              ),
                            ],
                          ),
                        )
                      else
                        ..._submissions.map((s) =>
                            _SubmissionCard(
                              submission: s,
                              maxScore:
                                  widget.activity.maxScore,
                              onGrade: () =>
                                  _showGradeDialog(s),
                            )),
                    ],
                  ),
                ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatPill(
      {required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontSize: 11, color: color)),
          ],
        ),
      );
}

class _SubmissionCard extends StatelessWidget {
  final Submission submission;
  final double maxScore;
  final VoidCallback onGrade;
  const _SubmissionCard(
      {required this.submission,
      required this.maxScore,
      required this.onGrade});

  Color _scoreColor(double s) =>
      s >= 4.0
          ? AppColors.mediumGreen
          : s >= 3.0
              ? AppColors.gold
              : const Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final date = submission.submittedAt.length >= 10
        ? submission.submittedAt.substring(0, 10)
        : submission.submittedAt;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: submission.isGraded
              ? AppColors.mediumGreen.withValues(alpha: 0.4)
              : const Color(0xFFE5EDE5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor:
                      const Color(0xFF0891B2).withValues(alpha: 0.1),
                  child: Text(
                    submission.studentName.isNotEmpty
                        ? submission.studentName[0]
                            .toUpperCase()
                        : 'E',
                    style: const TextStyle(
                        color: Color(0xFF0891B2),
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(submission.studentName,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: AppColors.darkGreen)),
                      Text(date,
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted)),
                    ],
                  ),
                ),
                if (submission.isGraded && submission.score != null)
                  Text(submission.score!.toStringAsFixed(1),
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _scoreColor(
                              submission.score!)))
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.gold
                          .withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: const Text('Pendiente',
                        style: TextStyle(
                            fontSize: 10,
                            color: AppColors.gold,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              submission.content,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.darkGreen),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            if (submission.feedback != null &&
                submission.feedback!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '💬 ${submission.feedback}',
                style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: Icon(
                    submission.isGraded
                        ? Icons.edit_outlined
                        : Icons.grade_outlined,
                    size: 16),
                label: Text(submission.isGraded
                    ? 'Editar nota'
                    : 'Calificar'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mediumGreen,
                  side: BorderSide(
                      color: AppColors.mediumGreen
                          .withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(
                      vertical: 10),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(10)),
                ),
                onPressed: onGrade,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Shared field widget ───────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final int maxLines;

  const _Field({
    required this.ctrl,
    required this.label,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(
              color: AppColors.textMuted, fontSize: 13),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: Color(0xFFD0DDD0))),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide:
                  const BorderSide(color: AppColors.darkGreen)),
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 12),
        ),
      );
}

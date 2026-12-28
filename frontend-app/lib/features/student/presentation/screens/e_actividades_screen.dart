// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_actividades_screen.dart
// Descripción  : Pantalla de actividades del estudiante. Lista las actividades
//                de sus cursos con estado (pendiente/entregado/calificado) y
//                permite abrir el detalle para entregar o ver la calificación.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, student_repository,
//                teacher_repository (Activity, Submission)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/student_repository.dart';
import '../../../teacher/data/teacher_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _EActState {}
class _EActLoading extends _EActState {}
class _EActLoaded extends _EActState {
  final List<Activity> activities;
  final List<Submission> submissions;
  _EActLoaded(this.activities, this.submissions);
}
class _EActError extends _EActState {
  final String msg;
  _EActError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _EActCubit extends Cubit<_EActState> {
  _EActCubit() : super(_EActLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        studentRepository.getMyActivities(),
        studentRepository.getMySubmissions(),
      ]);
      emit(_EActLoaded(
        results[0] as List<Activity>,
        results[1] as List<Submission>,
      ));
    } catch (e) {
      emit(_EActError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_EActLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class EActividadesScreen extends StatelessWidget {
  const EActividadesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _EActCubit(),
      child: const _EActView(),
    );
  }
}

class _EActView extends StatelessWidget {
  const _EActView();

  Widget _empty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 48),
            Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text('Sin actividades', style: TextStyle(color: AppColors.textMuted)),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_EActCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_EActCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Actividades',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            const Text('Tareas y evaluaciones',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _EActLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _EActError)
              Text(state.msg, style: TextStyle(color: Colors.red.shade600))
            else if (state is _EActLoaded)
              state.activities.isEmpty
                  ? _empty()
                  : Column(
                      children: state.activities.map((a) {
                        final sub = state.submissions
                            .where((s) => s.activityId == a.id)
                            .firstOrNull;
                        return _ActivityCard(activity: a, submission: sub);
                      }).toList(),
                    ),
          ],
        ),
      ),
    );
  }
}

// ── Activity Card ─────────────────────────────────────────────────────────────

class _ActivityCard extends StatelessWidget {
  final Activity activity;
  final Submission? submission;
  const _ActivityCard({required this.activity, this.submission});

  @override
  Widget build(BuildContext context) {
    final status = _statusFor(submission);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _ActivityDetailPage(
                activity: activity, submission: submission),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                        color: AppColors.gold.withAlpha(20),
                        borderRadius: BorderRadius.circular(9)),
                    child: const Icon(Icons.assignment_outlined, color: AppColors.gold, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(activity.title,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                        if (activity.courseName != null)
                          Text(activity.courseName!,
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  _StatusChip(status: status),
                ],
              ),
              if (activity.description != null && activity.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(activity.description!,
                    maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (activity.dueDate != null)
                    Text(
                      'Entrega: ${activity.dueDate!.length > 10 ? activity.dueDate!.substring(0, 10) : activity.dueDate!}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    )
                  else
                    const SizedBox.shrink(),
                  Text('Máx: ${activity.maxScore.toStringAsFixed(0)} pts',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
              if (submission != null && submission!.isGraded) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.mediumGreen.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Nota: ${submission!.score?.toStringAsFixed(1)} / ${activity.maxScore.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.darkGreen, fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  _SubmissionStatus _statusFor(Submission? sub) {
    if (sub == null) return _SubmissionStatus.pending;
    if (sub.isGraded) return _SubmissionStatus.graded;
    return _SubmissionStatus.submitted;
  }
}

enum _SubmissionStatus { pending, submitted, graded }

class _StatusChip extends StatelessWidget {
  final _SubmissionStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      _SubmissionStatus.pending =>
        ('Pendiente', const Color(0xFFFEF3C7), const Color(0xFFD97706)),
      _SubmissionStatus.submitted =>
        ('Entregado', const Color(0xFFDBEAFE), const Color(0xFF1D4ED8)),
      _SubmissionStatus.graded =>
        ('Calificado', const Color(0xFFDCFCE7), const Color(0xFF16A34A)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// ── Activity Detail Page ──────────────────────────────────────────────────────

class _ActivityDetailPage extends StatefulWidget {
  final Activity activity;
  final Submission? submission;
  const _ActivityDetailPage({required this.activity, this.submission});

  @override
  State<_ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<_ActivityDetailPage> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;
  Submission? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.submission;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: Text(widget.activity.title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoCard(activity: widget.activity),
            const SizedBox(height: 16),
            if (_sub == null || _sub!.status == 'MISSING')
              _SubmitForm(ctrl: _ctrl, loading: _loading, error: _error, onSubmit: _submit)
            else
              _SubmissionView(submission: _sub!, maxScore: widget.activity.maxScore),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_ctrl.text.trim().isEmpty) {
      setState(() => _error = 'Escribe tu respuesta antes de entregar');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final sub = await studentRepository.submitActivity({
        'activity': widget.activity.id,
        'content': _ctrl.text.trim(),
      });
      setState(() { _sub = sub; _loading = false; });
    } catch (e) {
      setState(() { _loading = false; _error = e.toString(); });
    }
  }
}

class _InfoCard extends StatelessWidget {
  final Activity activity;
  const _InfoCard({required this.activity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.gold.withAlpha(20), borderRadius: BorderRadius.circular(8)),
                child: Text('${activity.maxScore.toStringAsFixed(0)} pts',
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
              if (activity.dueDate != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule_outlined, size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        activity.dueDate!.length > 10 ? activity.dueDate!.substring(0, 10) : activity.dueDate!,
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          if (activity.description != null && activity.description!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(activity.description!, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.5)),
          ],
        ],
      ),
    );
  }
}

class _SubmitForm extends StatelessWidget {
  final TextEditingController ctrl;
  final bool loading;
  final String? error;
  final VoidCallback onSubmit;
  const _SubmitForm({required this.ctrl, required this.loading, this.error, required this.onSubmit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tu respuesta',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.darkGreen)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EDE5)),
          ),
          child: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'Escribe tu respuesta aquí...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14),
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
        ],
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: loading
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send_outlined, size: 18),
            label: Text(loading ? 'Entregando...' : 'Entregar actividad'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.mediumGreen,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: loading ? null : onSubmit,
          ),
        ),
      ],
    );
  }
}

class _SubmissionView extends StatelessWidget {
  final Submission submission;
  final double maxScore;
  const _SubmissionView({required this.submission, required this.maxScore});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Tu entrega',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.darkGreen)),
            const Spacer(),
            if (submission.isGraded)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
                child: Text('${submission.score?.toStringAsFixed(1)} / ${maxScore.toStringAsFixed(0)}',
                    style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.w700, fontSize: 13)),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFDBEAFE), borderRadius: BorderRadius.circular(20)),
                child: const Text('En revisión',
                    style: TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.w600, fontSize: 12)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE5EDE5)),
          ),
          child: Text(submission.content, style: const TextStyle(fontSize: 13, height: 1.5)),
        ),
        if (submission.isGraded && submission.feedback != null && submission.feedback!.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text('Retroalimentación del docente',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.darkGreen)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.mediumGreen.withAlpha(60)),
            ),
            child: Text(submission.feedback!, style: const TextStyle(fontSize: 13, color: AppColors.darkGreen, height: 1.5)),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          'Entregado: ${submission.submittedAt.length > 10 ? submission.submittedAt.substring(0, 10) : submission.submittedAt}',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    );
  }
}

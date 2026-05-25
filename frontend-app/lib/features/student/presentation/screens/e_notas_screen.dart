// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_notas_screen.dart
// Descripción  : Pantalla de calificaciones del estudiante. Lista las notas del
//                período actual con tarjeta de promedio general y tiles por
//                materia con color según rendimiento.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, student_repository,
//                rector_repository (GradeRecord)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/student_repository.dart';
import '../../../rector/data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _ENotasState {}
class _ENotasLoading extends _ENotasState {}
class _ENotasLoaded extends _ENotasState {
  final List<GradeRecord> grades;
  _ENotasLoaded(this.grades);
}
class _ENotasError extends _ENotasState {
  final String msg;
  _ENotasError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _ENotasCubit extends Cubit<_ENotasState> {
  _ENotasCubit() : super(_ENotasLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final grades = await studentRepository.getMyGrades();
      emit(_ENotasLoaded(grades));
    } catch (e) {
      emit(_ENotasError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_ENotasLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class ENotasScreen extends StatelessWidget {
  const ENotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _ENotasCubit(),
      child: const _ENotasView(),
    );
  }
}

class _ENotasView extends StatelessWidget {
  const _ENotasView();

  Widget _empty() => Center(child: Column(children: [
    const SizedBox(height: 48),
    Icon(Icons.grade_outlined, size: 56, color: Colors.grey.shade300),
    const SizedBox(height: 12),
    const Text('Sin calificaciones aún', style: TextStyle(color: AppColors.textMuted)),
  ]));

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_ENotasCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_ENotasCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Mis notas', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            Text('Calificaciones del período actual', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _ENotasLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _ENotasError)
              Text(state.msg, style: TextStyle(color: Colors.red.shade600))
            else if (state is _ENotasLoaded)
              state.grades.isEmpty
                  ? _empty()
                  : Column(
                      children: [
                        _AvgCard(avg: state.grades.map((g) => g.score).reduce((a, b) => a + b) / state.grades.length),
                        const SizedBox(height: 16),
                        ...state.grades.map((n) => _NotaTile(nota: n)),
                      ],
                    ),
          ],
        ),
      ),
    );
  }
}

class _AvgCard extends StatelessWidget {
  final double avg;
  const _AvgCard({required this.avg});

  Color get _color => avg >= 4.0 ? AppColors.mediumGreen : avg >= 3.0 ? AppColors.gold : Colors.red.shade500;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _color.withAlpha(80)),
      ),
      child: Row(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: _color.withAlpha(20), shape: BoxShape.circle),
            child: Center(child: Text(avg.toStringAsFixed(1), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _color))),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Promedio general', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              Text(avg >= 4.0 ? 'Excelente rendimiento' : avg >= 3.0 ? 'Rendimiento aceptable' : 'Necesita mejorar', style: TextStyle(color: _color, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotaTile extends StatelessWidget {
  final GradeRecord nota;
  const _NotaTile({required this.nota});

  Color _scoreColor(double s) => s >= 4.0 ? Colors.green.shade600 : s >= 3.0 ? AppColors.gold : Colors.red.shade600;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE5EDE5))),
      child: ListTile(
        leading: Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: _scoreColor(nota.score).withAlpha(20), borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(nota.score.toStringAsFixed(1), style: TextStyle(color: _scoreColor(nota.score), fontWeight: FontWeight.w800, fontSize: 15))),
        ),
        title: Text(nota.courseName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(nota.createdAt.length > 10 ? nota.createdAt.substring(0, 10) : nota.createdAt, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ),
    );
  }
}

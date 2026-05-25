// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_notas_screen.dart
// Descripción  : Pantalla de notas para el rol padre/acudiente. Permite
//                seleccionar entre los hijos registrados y consultar su
//                historial de calificaciones por período.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, parent_repository, rector_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/parent_repository.dart';
import '../../../rector/data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _PNotasChildState {}
class _PNotasChildLoading extends _PNotasChildState {}
class _PNotasChildLoaded extends _PNotasChildState {
  final List<ChildInfo> children;
  _PNotasChildLoaded(this.children);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _PNotasChildCubit extends Cubit<_PNotasChildState> {
  _PNotasChildCubit() : super(_PNotasChildLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final children = await parentRepository.getMyChildren();
      emit(_PNotasChildLoaded(children));
    } catch (_) {
      emit(_PNotasChildLoaded([]));
    }
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class PNotasScreen extends StatelessWidget {
  const PNotasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _PNotasChildCubit(),
      child: const _PNotasView(),
    );
  }
}

class _PNotasView extends StatefulWidget {
  const _PNotasView();

  @override
  State<_PNotasView> createState() => _PNotasViewState();
}

class _PNotasViewState extends State<_PNotasView> {
  String? _selectedChildId;
  List<GradeRecord> _grades = [];
  bool _loadingGrades = false;

  Future<void> _loadGrades(String childId) async {
    setState(() { _selectedChildId = childId; _loadingGrades = true; });
    try {
      final g = await parentRepository.getChildGrades(childId);
      setState(() { _grades = g; });
    } catch (_) {
      setState(() { _grades = []; });
    } finally {
      setState(() { _loadingGrades = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final childState = context.watch<_PNotasChildCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Calificaciones', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
                Text('Notas de tus hijos', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
          ),
          if (childState is _PNotasChildLoaded && childState.children.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: childState.children.map((c) => GestureDetector(
                    onTap: () => _loadGrades(c.userId),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: _selectedChildId == c.userId ? const Color(0xFFDB2777) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _selectedChildId == c.userId ? const Color(0xFFDB2777) : const Color(0xFFE5EDE5)),
                      ),
                      child: Text(c.name.split(' ').first, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _selectedChildId == c.userId ? Colors.white : AppColors.textMuted)),
                    ),
                  )).toList(),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: _loadingGrades
                ? const Center(child: CircularProgressIndicator())
                : _selectedChildId == null
                    ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(Icons.child_care, size: 56, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text('Selecciona un hijo para ver sus notas', style: TextStyle(color: AppColors.textMuted), textAlign: TextAlign.center),
                      ]))
                    : _grades.isEmpty
                        ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Icon(Icons.grade_outlined, size: 56, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            const Text('Sin calificaciones registradas', style: TextStyle(color: AppColors.textMuted)),
                          ]))
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: _grades.length,
                            itemBuilder: (_, i) => _NotaTile(nota: _grades[i]),
                          ),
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

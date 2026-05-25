// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_actividades_screen.dart
// Descripción  : Pantalla de actividades LMS para el rol padre/acudiente.
//                Muestra las actividades del grupo de cada hijo; si hay varios
//                hijos permite seleccionar cuál consultar mediante chips.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, parent_repository, teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/parent_repository.dart';
import '../../../teacher/data/teacher_repository.dart' show Activity;

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _PActState {}
class _PActLoading extends _PActState {}
class _PActLoaded extends _PActState {
  final List<Activity> activities;
  _PActLoaded(this.activities);
}
class _PActError extends _PActState {
  final String msg;
  _PActError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _PActCubit extends Cubit<_PActState> {
  String _groupId;
  _PActCubit(this._groupId) : super(_PActLoading()) { _load(); }

  Future<void> _load() async {
    emit(_PActLoading());
    try {
      final activities = await parentRepository.getChildActivities(_groupId);
      emit(_PActLoaded(activities));
    } catch (e) {
      emit(_PActError(e.toString()));
    }
  }

  void changeGroup(String groupId) {
    _groupId = groupId;
    _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class PActividadesScreen extends StatefulWidget {
  final List<ChildInfo> children;
  const PActividadesScreen({super.key, required this.children});

  @override
  State<PActividadesScreen> createState() => _PActividadesScreenState();
}

class _PActividadesScreenState extends State<PActividadesScreen> {
  late ChildInfo _selected;
  late _PActCubit _cubit;

  @override
  void initState() {
    super.initState();
    _selected = widget.children.first;
    _cubit = _PActCubit(_selected.groupId);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  void _selectChild(ChildInfo child) {
    setState(() => _selected = child);
    _cubit.changeGroup(child.groupId);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: Scaffold(
        backgroundColor: AppColors.bgPage,
        appBar: AppBar(
          backgroundColor: AppColors.darkGreen,
          foregroundColor: Colors.white,
          title: const Text('Actividades',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.children.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.children.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final child = widget.children[i];
                      final sel = child.userId == _selected.userId;
                      return ChoiceChip(
                        label: Text(child.name.split(' ').first,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: sel ? Colors.white : AppColors.darkGreen)),
                        selected: sel,
                        selectedColor: const Color(0xFFEC4899),
                        backgroundColor: Colors.white,
                        side: BorderSide(
                            color: sel ? const Color(0xFFEC4899) : const Color(0xFFD0DDD0)),
                        onSelected: (_) => _selectChild(child),
                      );
                    },
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_selected.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.darkGreen)),
                  Text('${_selected.gradeName} · ${_selected.groupName}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: BlocBuilder<_PActCubit, _PActState>(
                builder: (context, state) {
                  if (state is _PActLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is _PActError) {
                    return Center(
                        child: Text(state.msg,
                            style: TextStyle(color: Colors.red.shade600, fontSize: 13)));
                  }
                  final activities = (state as _PActLoaded).activities;
                  if (activities.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.assignment_outlined, size: 56, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          const Text('Sin actividades registradas',
                              style: TextStyle(color: AppColors.textMuted)),
                        ],
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async => context.read<_PActCubit>().changeGroup(_selected.groupId),
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                      itemCount: activities.length,
                      itemBuilder: (_, i) => _ActivityTile(activity: activities[i]),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final Activity activity;
  const _ActivityTile({required this.activity});

  static const _typeColor = {
    'TASK':  Color(0xFF0891B2),
    'FORM':  Color(0xFF7C3AED),
    'PDF':   Color(0xFFDC2626),
    'FORUM': Color(0xFF16A34A),
  };

  static const _typeLabel = {
    'TASK':  'Tarea',
    'FORM':  'Formulario',
    'PDF':   'PDF',
    'FORUM': 'Foro',
  };

  static const _typeIcon = {
    'TASK':  Icons.assignment_outlined,
    'FORM':  Icons.quiz_outlined,
    'PDF':   Icons.picture_as_pdf_outlined,
    'FORUM': Icons.forum_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final color = _typeColor[activity.type] ?? AppColors.mediumGreen;
    final label = _typeLabel[activity.type] ?? activity.type;
    final icon  = _typeIcon[activity.type]  ?? Icons.assignment_outlined;

    String? dueLabel;
    if (activity.dueDate != null && activity.dueDate!.length >= 10) {
      dueLabel = activity.dueDate!.substring(0, 10);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 42, height: 42,
          decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(activity.title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.darkGreen)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activity.description?.isNotEmpty == true) ...[
              const SizedBox(height: 2),
              Text(activity.description!,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                _Chip(label: label, color: color),
                if (dueLabel != null)
                  _Chip(label: 'Entrega: $dueLabel', color: AppColors.textMuted),
              ],
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color.withAlpha(20), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

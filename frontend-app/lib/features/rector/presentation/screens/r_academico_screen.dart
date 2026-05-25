// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_academico_screen.dart
// Descripción  : Pantalla de gestión académica con tres pestañas: Períodos,
//                Grados y Grupos. Permite crear, editar y eliminar entidades
//                académicas de la institución mediante diálogos modales.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_provider, rector_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

// ── States ────────────────────────────────────────────────────────────────────
sealed class _PeriodsState {}
class _PeriodsLoading extends _PeriodsState {}
class _PeriodsLoaded extends _PeriodsState {
  final List<AcademicPeriod> periods;
  _PeriodsLoaded(this.periods);
}
class _PeriodsError extends _PeriodsState {
  final String msg;
  _PeriodsError(this.msg);
}

sealed class _GradesState {}
class _GradesLoading extends _GradesState {}
class _GradesLoaded extends _GradesState {
  final List<Grade> grades;
  _GradesLoaded(this.grades);
}
class _GradesError extends _GradesState {
  final String msg;
  _GradesError(this.msg);
}

sealed class _GroupsState {}
class _GroupsLoading extends _GroupsState {}
class _GroupsLoaded extends _GroupsState {
  final List<Group> groups;
  _GroupsLoaded(this.groups);
}
class _GroupsError extends _GroupsState {
  final String msg;
  _GroupsError(this.msg);
}

// ── Cubits ────────────────────────────────────────────────────────────────────
class _PeriodsCubit extends Cubit<_PeriodsState> {
  final String instId;
  _PeriodsCubit(this.instId) : super(_PeriodsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final periods = await rectorRepository.getPeriods(instId);
      emit(_PeriodsLoaded(periods));
    } catch (e) {
      emit(_PeriodsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_PeriodsLoading());
    await _load();
  }
}

class _GradesCubit extends Cubit<_GradesState> {
  final String instId;
  _GradesCubit(this.instId) : super(_GradesLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final grades = await rectorRepository.getGrades(instId);
      emit(_GradesLoaded(grades));
    } catch (e) {
      emit(_GradesError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_GradesLoading());
    await _load();
  }
}

class _GroupsCubit extends Cubit<_GroupsState> {
  final String instId;
  _GroupsCubit(this.instId) : super(_GroupsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final groups = await rectorRepository.getGroups(instId);
      emit(_GroupsLoaded(groups));
    } catch (e) {
      emit(_GroupsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_GroupsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class RAcademicoScreen extends StatelessWidget {
  const RAcademicoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)
            ?.institutionId ?? '';
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => _PeriodsCubit(instId)),
        BlocProvider(create: (_) => _GradesCubit(instId)),
        BlocProvider(create: (_) => _GroupsCubit(instId)),
      ],
      child: _RAcademicoView(instId: instId),
    );
  }
}

class _RAcademicoView extends StatefulWidget {
  final String instId;
  const _RAcademicoView({required this.instId});

  @override
  State<_RAcademicoView> createState() => _RAcademicoViewState();
}

class _RAcademicoViewState extends State<_RAcademicoView>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  void _showPeriodDialog() {
    showDialog(
      context: context,
      builder: (_) => _PeriodDialog(
        institutionId: widget.instId,
        onCreated: () => context.read<_PeriodsCubit>().reload(),
      ),
    );
  }

  void _showGradeDialog() {
    showDialog(
      context: context,
      builder: (_) => _GradeDialog(
        institutionId: widget.instId,
        onCreated: () => context.read<_GradesCubit>().reload(),
      ),
    );
  }

  void _showGroupDialog() {
    showDialog(
      context: context,
      builder: (_) => _GroupDialog(
        institutionId: widget.instId,
        onCreated: () => context.read<_GroupsCubit>().reload(),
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
                Text('Académico',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen)),
                const Text('Períodos y grados de la institución',
                    style:
                        TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 16),
              ],
            ),
          ),
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tab,
              tabs: const [
                Tab(text: 'Períodos'),
                Tab(text: 'Grados'),
                Tab(text: 'Grupos'),
              ],
              labelColor: AppColors.mediumGreen,
              indicatorColor: AppColors.mediumGreen,
              unselectedLabelColor: AppColors.textMuted,
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _PeriodsTab(instId: widget.instId),
                _GradesTab(),
                _GroupsTab(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(switch (_tab.index) {
          0 => 'Nuevo período',
          1 => 'Nuevo grado',
          _ => 'Nuevo grupo',
        }),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => switch (_tab.index) {
          0 => _showPeriodDialog(),
          1 => _showGradeDialog(),
          _ => _showGroupDialog(),
        },
      ),
    );
  }
}

// ── Tabs ──────────────────────────────────────────────────────────────────────
class _PeriodsTab extends StatelessWidget {
  final String instId;
  const _PeriodsTab({required this.instId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_PeriodsCubit, _PeriodsState>(
      builder: (context, state) {
        if (state is _PeriodsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _PeriodsError) {
          return Center(child: Text(state.msg));
        }
        final list = (state as _PeriodsLoaded).periods;
        return RefreshIndicator(
          onRefresh: () => context.read<_PeriodsCubit>().reload(),
          child: list.isEmpty
              ? _empty('Sin períodos académicos')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _PeriodTile(
                    period: list[i],
                    onToggleActive: () async {
                      await rectorRepository.updatePeriod(list[i].id, {
                        'is_active': !list[i].isActive,
                        'institution': instId,
                      });
                      if (context.mounted) {
                        context.read<_PeriodsCubit>().reload();
                      }
                    },
                  ),
                ),
        );
      },
    );
  }
}

class _GradesTab extends StatelessWidget {
  const _GradesTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_GradesCubit, _GradesState>(
      builder: (context, state) {
        if (state is _GradesLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _GradesError) {
          return Center(child: Text(state.msg));
        }
        final list = (state as _GradesLoaded).grades;
        return RefreshIndicator(
          onRefresh: () => context.read<_GradesCubit>().reload(),
          child: list.isEmpty
              ? _empty('Sin grados registrados')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _GradeTile(
                    grade: list[i],
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Eliminar grado'),
                          content: Text(
                              '¿Eliminar "${list[i].name}"? Esta acción no se puede deshacer.'),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancelar')),
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Eliminar',
                                    style:
                                        TextStyle(color: Colors.red))),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await rectorRepository.deleteGrade(list[i].id);
                        if (context.mounted) {
                          context.read<_GradesCubit>().reload();
                        }
                      }
                    },
                  ),
                ),
        );
      },
    );
  }
}

class _GroupsTab extends StatelessWidget {
  const _GroupsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_GroupsCubit, _GroupsState>(
      builder: (context, state) {
        if (state is _GroupsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _GroupsError) {
          return Center(child: Text(state.msg));
        }
        final list = (state as _GroupsLoaded).groups;
        return RefreshIndicator(
          onRefresh: () => context.read<_GroupsCubit>().reload(),
          child: list.isEmpty
              ? _empty('Sin grupos registrados')
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) => _GroupTile(
                    group: list[i],
                    onDelete: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Eliminar grupo'),
                          content: Text(
                              '¿Eliminar "${list[i].name}"? Esta acción no se puede deshacer.'),
                          actions: [
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, false),
                                child: const Text('Cancelar')),
                            TextButton(
                                onPressed: () =>
                                    Navigator.pop(context, true),
                                child: const Text('Eliminar',
                                    style:
                                        TextStyle(color: Colors.red))),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await rectorRepository.deleteGroup(list[i].id);
                        if (context.mounted) {
                          context.read<_GroupsCubit>().reload();
                        }
                      }
                    },
                  ),
                ),
        );
      },
    );
  }
}

Widget _empty(String msg) => Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.school_outlined, size: 56, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: AppColors.textMuted)),
        ],
      ),
    );

// ── Group tile ────────────────────────────────────────────────────────────────
class _GroupTile extends StatelessWidget {
  final Group group;
  final Future<void> Function()? onDelete;
  const _GroupTile({required this.group, this.onDelete});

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
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF0891B2).withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.groups_outlined,
              color: Color(0xFF0891B2), size: 20),
        ),
        title: Text(group.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: group.gradeName.isNotEmpty
            ? Text(group.gradeName,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted))
            : null,
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                tooltip: 'Eliminar',
                onPressed: onDelete,
              )
            : null,
      ),
    );
  }
}

// ── Group dialog ──────────────────────────────────────────────────────────────
class _GroupDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _GroupDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_GroupDialog> createState() => _GroupDialogState();
}

class _GroupDialogState extends State<_GroupDialog> {
  final _name = TextEditingController();
  List<Grade> _grades = [];
  String? _gradeId;
  bool _loading = false;
  bool _initing = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    rectorRepository.getGrades(widget.institutionId).then((grades) {
      if (!mounted) return;
      setState(() {
        _grades = grades;
        _gradeId = grades.isNotEmpty ? grades.first.id : null;
        _initing = false;
      });
    }).catchError((_) {
      if (mounted) setState(() => _initing = false);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nuevo grupo',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: _initing
          ? const SizedBox(
              height: 60,
              child: Center(child: CircularProgressIndicator()))
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del grupo *',
                    hintText: 'ej: 6A, Grupo Alpha',
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 12),
                if (_grades.isEmpty)
                  const Text('Sin grados — crea uno primero',
                      style:
                          TextStyle(color: Colors.orange, fontSize: 12))
                else
                  DropdownButtonFormField<String>(
                    initialValue: _gradeId,
                    decoration:
                        const InputDecoration(labelText: 'Grado *'),
                    items: _grades
                        .map((g) => DropdownMenuItem(
                            value: g.id,
                            child: Text(g.name,
                                style:
                                    const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _gradeId = v);
                    },
                  ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!,
                      style: const TextStyle(
                          color: Colors.red, fontSize: 12)),
                ],
              ],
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
    final n = _name.text.trim();
    if (n.isEmpty || _gradeId == null) {
      setState(() => _error = 'Nombre y grado son obligatorios');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createGroup({
        'institution': widget.institutionId,
        'grade': _gradeId,
        'name': n,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } catch (ex) {
      setState(() {
        _loading = false;
        _error = ex.toString();
      });
    }
  }
}

// ── Period dialog ─────────────────────────────────────────────────────────────
class _PeriodDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _PeriodDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  final _year =
      TextEditingController(text: DateTime.now().year.toString());
  int _number = 1;
  final _name = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _year.dispose();
    _name.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nuevo período académico',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _year,
                  decoration: const InputDecoration(labelText: 'Año'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _number,
                  decoration: const InputDecoration(labelText: 'N°'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('1')),
                    DropdownMenuItem(value: 2, child: Text('2')),
                  ],
                  onChanged: (v) => setState(() => _number = v ?? 1),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'ej: Semestre 1 2025',
              ),
            ),
            const SizedBox(height: 12),
            _DateField(ctrl: _start, label: 'Fecha inicio *'),
            const SizedBox(height: 12),
            _DateField(ctrl: _end, label: 'Fecha fin *'),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!,
                  style:
                      const TextStyle(color: Colors.red, fontSize: 12)),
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
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final year = int.tryParse(_year.text.trim());
    final start = _start.text.trim();
    final end = _end.text.trim();

    if (year == null || start.isEmpty || end.isEmpty) {
      setState(
          () => _error = 'Año, fecha inicio y fin son obligatorios');
      return;
    }
    final name = _name.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createPeriod({
        'institution': widget.institutionId,
        'year': year,
        'number': _number,
        'name': name.isEmpty ? 'Período $_number - $year' : name,
        'start_date': start,
        'end_date': end,
        'is_active': false,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg;
      if (data is Map) {
        msg = data['error']?.toString() ??
            data['detail']?.toString() ??
            (data['non_field_errors'] as List?)?.first?.toString() ??
            data.values.first.toString();
      } else {
        msg = 'Error al crear el período (${e.response?.statusCode})';
      }
      setState(() {
        _loading = false;
        _error = msg;
      });
    } catch (ex) {
      setState(() {
        _loading = false;
        _error = ex.toString();
      });
    }
  }
}

// ── Grade dialog ──────────────────────────────────────────────────────────────
class _GradeDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _GradeDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_GradeDialog> createState() => _GradeDialogState();
}

class _GradeDialogState extends State<_GradeDialog> {
  final _name = TextEditingController();
  final _order = TextEditingController(text: '1');
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _order.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Nuevo grado',
          style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: AppColors.darkGreen)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Nombre del grado',
              hintText: 'ej: Sexto, 6° Grado',
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _order,
            decoration:
                const InputDecoration(labelText: 'Posición (orden)'),
            keyboardType: TextInputType.number,
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style:
                    const TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ],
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
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final n = _name.text.trim();
    final order = int.tryParse(_order.text.trim()) ?? 1;
    if (n.isEmpty) {
      setState(() => _error = 'El nombre es obligatorio');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await rectorRepository.createGrade({
        'institution': widget.institutionId,
        'name': n,
        'order_index': order,
      });
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } catch (ex) {
      setState(() {
        _loading = false;
        _error = ex.toString();
      });
    }
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────
class _DateField extends StatefulWidget {
  final TextEditingController ctrl;
  final String label;
  const _DateField({required this.ctrl, required this.label});

  @override
  State<_DateField> createState() => _DateFieldState();
}

class _DateFieldState extends State<_DateField> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.ctrl,
      readOnly: true,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: 'AAAA-MM-DD',
        suffixIcon: const Icon(Icons.calendar_today, size: 18),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2040),
        );
        if (picked != null) {
          setState(() {
            widget.ctrl.text =
                '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
          });
        }
      },
    );
  }
}

class _PeriodTile extends StatefulWidget {
  final AcademicPeriod period;
  final Future<void> Function()? onToggleActive;
  const _PeriodTile({required this.period, this.onToggleActive});

  @override
  State<_PeriodTile> createState() => _PeriodTileState();
}

class _PeriodTileState extends State<_PeriodTile> {
  bool _toggling = false;

  @override
  Widget build(BuildContext context) {
    final period = widget.period;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: period.isActive
              ? AppColors.mediumGreen.withAlpha(80)
              : const Color(0xFFE5EDE5),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: period.isActive
                ? AppColors.mediumGreen.withAlpha(25)
                : Colors.grey.withAlpha(20),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.calendar_today_outlined,
              color: period.isActive
                  ? AppColors.mediumGreen
                  : Colors.grey,
              size: 18),
        ),
        title: Text(period.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text('${period.startDate} — ${period.endDate}',
            style: const TextStyle(
                color: AppColors.textMuted, fontSize: 12)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (period.isActive)
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: Colors.green.withAlpha(20),
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('Activo',
                    style: TextStyle(
                        fontSize: 10,
                        color: Colors.green,
                        fontWeight: FontWeight.w600)),
              ),
            if (widget.onToggleActive != null)
              _toggling
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2)))
                  : IconButton(
                      icon: Icon(
                          period.isActive
                              ? Icons.pause_circle_outline
                              : Icons.play_circle_outline,
                          color: period.isActive
                              ? Colors.orange
                              : AppColors.mediumGreen,
                          size: 22),
                      tooltip:
                          period.isActive ? 'Desactivar' : 'Activar',
                      onPressed: () async {
                        setState(() => _toggling = true);
                        try {
                          await widget.onToggleActive!();
                        } finally {
                          if (mounted) setState(() => _toggling = false);
                        }
                      },
                    ),
          ],
        ),
      ),
    );
  }
}

class _GradeTile extends StatelessWidget {
  final Grade grade;
  final Future<void> Function()? onDelete;
  const _GradeTile({required this.grade, this.onDelete});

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
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
              color: AppColors.gold.withAlpha(25),
              borderRadius: BorderRadius.circular(10)),
          child: Center(
            child: Text('${grade.orderIndex}',
                style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
        ),
        title: Text(grade.name,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.red, size: 20),
                tooltip: 'Eliminar',
                onPressed: onDelete,
              )
            : null,
      ),
    );
  }
}

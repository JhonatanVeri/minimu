// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_institution_detail_screen.dart
// Descripción  : Pantalla de detalle de institución para el superadmin. Muestra
//                5 pestañas: Docentes, Períodos, Grados, Cursos y Estudiantes,
//                permitiendo gestionar todos los recursos de la institución.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, sa_repository, institution_model,
//                rector_repository, teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/sa_repository.dart';
import '../../../../features/auth/domain/institution_model.dart';
import '../../../../features/rector/data/rector_repository.dart';
import '../../../../features/teacher/data/teacher_repository.dart';

// ── Genérico: estado y cubit para listas ──────────────────────────────────────

sealed class _ListState<T> {}
class _ListLoading<T> extends _ListState<T> {}
class _ListLoaded<T> extends _ListState<T> {
  final List<T> items;
  _ListLoaded(this.items);
}
class _ListError<T> extends _ListState<T> {
  final Object error;
  _ListError(this.error);
}

class _StaffCubit extends Cubit<_ListState<StaffMember>> {
  final String instId;
  _StaffCubit(this.instId) : super(_ListLoading()) { _load(); }
  Future<void> _load() async {
    try { emit(_ListLoaded(await saRepositoryProvider.getStaff(instId))); }
    catch (e) { emit(_ListError(e)); }
  }
  Future<void> reload() async { emit(_ListLoading()); await _load(); }
}

class _PeriodsCubit extends Cubit<_ListState<AcademicPeriod>> {
  final String instId;
  _PeriodsCubit(this.instId) : super(_ListLoading()) { _load(); }
  Future<void> _load() async {
    try { emit(_ListLoaded(await saRepositoryProvider.getPeriods(instId))); }
    catch (e) { emit(_ListError(e)); }
  }
  Future<void> reload() async { emit(_ListLoading()); await _load(); }
}

class _GradesCubit extends Cubit<_ListState<Grade>> {
  final String instId;
  _GradesCubit(this.instId) : super(_ListLoading()) { _load(); }
  Future<void> _load() async {
    try { emit(_ListLoaded(await saRepositoryProvider.getGrades(instId))); }
    catch (e) { emit(_ListError(e)); }
  }
  Future<void> reload() async { emit(_ListLoading()); await _load(); }
}

class _CoursesCubit extends Cubit<_ListState<Course>> {
  final String instId;
  _CoursesCubit(this.instId) : super(_ListLoading()) { _load(); }
  Future<void> _load() async {
    try { emit(_ListLoaded(await saRepositoryProvider.getCourses(instId))); }
    catch (e) { emit(_ListError(e)); }
  }
  Future<void> reload() async { emit(_ListLoading()); await _load(); }
}

class _StudentsCubit extends Cubit<_ListState<StudentRecord>> {
  final String instId;
  _StudentsCubit(this.instId) : super(_ListLoading()) { _load(); }
  Future<void> _load() async {
    try { emit(_ListLoaded(await saRepositoryProvider.getStudents(instId))); }
    catch (e) { emit(_ListError(e)); }
  }
  Future<void> reload() async { emit(_ListLoading()); await _load(); }
}

// ── Main screen ───────────────────────────────────────────────────────────────

class SaInstitutionDetailScreen extends StatefulWidget {
  final InstitutionModel institution;
  const SaInstitutionDetailScreen({super.key, required this.institution});

  @override
  State<SaInstitutionDetailScreen> createState() => _DetailState();
}

class _DetailState extends State<SaInstitutionDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Color get _primary {
    try {
      return Color(int.parse(
          widget.institution.primaryColor.replaceFirst('#', 'FF'),
          radix: 16));
    } catch (_) {
      return AppColors.mediumGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final inst = widget.institution;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => _StaffCubit(inst.id)),
        BlocProvider(create: (_) => _PeriodsCubit(inst.id)),
        BlocProvider(create: (_) => _GradesCubit(inst.id)),
        BlocProvider(create: (_) => _CoursesCubit(inst.id)),
        BlocProvider(create: (_) => _StudentsCubit(inst.id)),
      ],
      child: Scaffold(
        backgroundColor: AppColors.bgPage,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: const BackButton(color: AppColors.darkGreen),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                inst.name,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen),
              ),
              Text(
                'NIT: ${inst.nit ?? "-"}  ·  ${inst.isActive ? "Activa" : "Suspendida"}',
                style:
                    const TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
            ],
          ),
          bottom: TabBar(
            controller: _tab,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            indicatorColor: _primary,
            labelColor: _primary,
            unselectedLabelColor: AppColors.textMuted,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            tabs: const [
              Tab(text: 'Docentes'),
              Tab(text: 'Períodos'),
              Tab(text: 'Grados'),
              Tab(text: 'Cursos'),
              Tab(text: 'Estudiantes'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tab,
          children: [
            _StaffTab(institution: inst),
            _PeriodsTab(institution: inst),
            _GradesTab(institution: inst),
            _CoursesTab(institution: inst),
            _StudentsTab(institution: inst),
          ],
        ),
      ),
    );
  }
}

// ── Docentes tab ──────────────────────────────────────────────────────────────

class _StaffTab extends StatelessWidget {
  final InstitutionModel institution;
  const _StaffTab({required this.institution});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_StaffCubit>().state;
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Builder(builder: (context) {
        if (state is _ListLoading<StaffMember>) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _ListError<StaffMember>) {
          return _Err(state.error, () => context.read<_StaffCubit>().reload());
        }
        final list = (state as _ListLoaded<StaffMember>).items;
        if (list.isEmpty) {
          return const _Empty(
            Icons.people_outline,
            'Sin docentes registrados',
            'Crea el primer docente con el botón +',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => context.read<_StaffCubit>().reload(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final m = list[i];
              return _ItemCard(
                icon: Icons.person_outline,
                title: m.name.isNotEmpty ? m.name : m.email,
                subtitle: '${m.email}  ·  ${m.role}',
                badge: m.isActive ? 'Activo' : 'Inactivo',
                badgeActive: m.isActive,
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo docente'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _TeacherDialog(
            institutionId: institution.id,
            onCreated: () => context.read<_StaffCubit>().reload(),
          ),
        ),
      ),
    );
  }
}

class _TeacherDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _TeacherDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_TeacherDialog> createState() => _TeacherDialogState();
}

class _TeacherDialogState extends State<_TeacherDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_result != null) {
      return AlertDialog(
        title: const Text('Docente creado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nombre: ${_result!['name']}'),
            Text('Correo: ${_result!['email']}'),
            const SizedBox(height: 10),
            const Text('Contraseña temporal:',
                style: TextStyle(fontWeight: FontWeight.w600)),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_result!['temp_password']}',
                    style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        color: AppColors.darkGreen),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  tooltip: 'Copiar',
                  onPressed: () => Clipboard.setData(ClipboardData(
                      text: '${_result!['temp_password']}')),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              _result!['email_sent'] == true
                  ? 'Correo enviado con credenciales.'
                  : 'No se pudo enviar el correo.',
              style: TextStyle(
                fontSize: 12,
                color: _result!['email_sent'] == true
                    ? Colors.green.shade700
                    : Colors.orange.shade700,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Listo')),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Nuevo docente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            decoration:
                const InputDecoration(labelText: 'Nombre completo'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            decoration:
                const InputDecoration(labelText: 'Correo electrónico'),
            keyboardType: TextInputType.emailAddress,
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
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final n = _name.text.trim();
    final e = _email.text.trim();
    if (n.isEmpty || e.isEmpty) {
      setState(() => _error = 'Nombre y correo son obligatorios');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res =
          await saRepositoryProvider.createTeacher(widget.institutionId, n, e);
      setState(() {
        _loading = false;
        _result = res;
      });
      widget.onCreated();
    } catch (ex) {
      setState(() {
        _loading = false;
        _error = ex.toString();
      });
    }
  }
}

// ── Períodos tab ──────────────────────────────────────────────────────────────

class _PeriodsTab extends StatelessWidget {
  final InstitutionModel institution;
  const _PeriodsTab({required this.institution});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_PeriodsCubit>().state;
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Builder(builder: (context) {
        if (state is _ListLoading<AcademicPeriod>) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _ListError<AcademicPeriod>) {
          return _Err(state.error, () => context.read<_PeriodsCubit>().reload());
        }
        final list = (state as _ListLoaded<AcademicPeriod>).items;
        if (list.isEmpty) {
          return const _Empty(
            Icons.calendar_today_outlined,
            'Sin períodos académicos',
            'Crea el primer período con el botón +',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => context.read<_PeriodsCubit>().reload(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              final start = p.startDate.length >= 10
                  ? p.startDate.substring(0, 10)
                  : p.startDate;
              final end = p.endDate.length >= 10
                  ? p.endDate.substring(0, 10)
                  : p.endDate;
              return _ItemCard(
                icon: Icons.calendar_today_outlined,
                title: p.name,
                subtitle: '${p.year}  ·  Período ${p.number}  ·  $start → $end',
                badge: p.isActive ? 'Activo' : 'Inactivo',
                badgeActive: p.isActive,
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo período'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _PeriodDialog(
            institutionId: institution.id,
            onCreated: () => context.read<_PeriodsCubit>().reload(),
          ),
        ),
      ),
    );
  }
}

class _PeriodDialog extends StatefulWidget {
  final String institutionId;
  final VoidCallback onCreated;
  const _PeriodDialog(
      {required this.institutionId, required this.onCreated});

  @override
  State<_PeriodDialog> createState() => _PeriodDialogState();
}

class _PeriodDialogState extends State<_PeriodDialog> {
  final _year = TextEditingController(
      text: DateTime.now().year.toString());
  final _number = TextEditingController(text: '1');
  final _name = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _year.dispose();
    _number.dispose();
    _name.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo período académico'),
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
                child: TextField(
                  controller: _number,
                  decoration: const InputDecoration(labelText: 'N°'),
                  keyboardType: TextInputType.number,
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
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Crear'),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final year = int.tryParse(_year.text.trim());
    final number = int.tryParse(_number.text.trim());
    final start = _start.text.trim();
    final end = _end.text.trim();

    if (year == null || number == null || start.isEmpty || end.isEmpty) {
      setState(() => _error = 'Año, N°, fecha inicio y fin son obligatorios');
      return;
    }
    final name = _name.text.trim();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await saRepositoryProvider.createPeriod({
        'institution': widget.institutionId,
        'year': year,
        'number': number,
        'name': name.isEmpty ? 'Período $number - $year' : name,
        'start_date': start,
        'end_date': end,
        'is_active': true,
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
          lastDate: DateTime(2035),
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

// ── Grados tab ────────────────────────────────────────────────────────────────

class _GradesTab extends StatelessWidget {
  final InstitutionModel institution;
  const _GradesTab({required this.institution});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_GradesCubit>().state;
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Builder(builder: (context) {
        if (state is _ListLoading<Grade>) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _ListError<Grade>) {
          return _Err(state.error, () => context.read<_GradesCubit>().reload());
        }
        final list = (state as _ListLoaded<Grade>).items;
        if (list.isEmpty) {
          return const _Empty(
            Icons.school_outlined,
            'Sin grados registrados',
            'Agrega los grados (ej: 6°, 7°, 8°...)',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => context.read<_GradesCubit>().reload(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (_, i) {
              final g = list[i];
              return _ItemCard(
                icon: Icons.school_outlined,
                title: g.name,
                subtitle: 'Orden: ${g.orderIndex}',
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Nuevo grado'),
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _GradeDialog(
            institutionId: institution.id,
            onCreated: () => context.read<_GradesCubit>().reload(),
          ),
        ),
      ),
    );
  }
}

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
      title: const Text('Nuevo grado'),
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
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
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
      await saRepositoryProvider.createGrade({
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

// ── Cursos tab ────────────────────────────────────────────────────────────────

class _CoursesTab extends StatelessWidget {
  final InstitutionModel institution;
  const _CoursesTab({required this.institution});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_CoursesCubit>().state;
    if (state is _ListLoading<Course>) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is _ListError<Course>) {
      return _Err(state.error, () => context.read<_CoursesCubit>().reload());
    }
    final list = (state as _ListLoaded<Course>).items;
    if (list.isEmpty) {
      return const _Empty(
        Icons.book_outlined,
        'Sin cursos',
        'Los cursos se crean desde el panel del rector una vez haya grados, grupos, materias y docentes.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => context.read<_CoursesCubit>().reload(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final c = list[i];
          return _ItemCard(
            icon: Icons.book_outlined,
            title: c.subjectName,
            subtitle:
                '${c.groupName}  ·  ${c.gradeName}  ·  ${c.periodName}',
          );
        },
      ),
    );
  }
}

// ── Estudiantes tab ───────────────────────────────────────────────────────────

class _StudentsTab extends StatelessWidget {
  final InstitutionModel institution;
  const _StudentsTab({required this.institution});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_StudentsCubit>().state;
    if (state is _ListLoading<StudentRecord>) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state is _ListError<StudentRecord>) {
      return _Err(state.error, () => context.read<_StudentsCubit>().reload());
    }
    final list = (state as _ListLoaded<StudentRecord>).items;
    if (list.isEmpty) {
      return const _Empty(
        Icons.people_alt_outlined,
        'Sin estudiantes',
        'Los estudiantes se registran desde el panel del rector.',
      );
    }
    return RefreshIndicator(
      onRefresh: () async => context.read<_StudentsCubit>().reload(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) {
          final s = list[i];
          return _ItemCard(
            icon: Icons.face_outlined,
            title: s.name.isNotEmpty ? s.name : s.email,
            subtitle:
                '${s.email}  ·  ${s.gradeName}  ·  ${s.groupName}',
          );
        },
      ),
    );
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _ItemCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final bool badgeActive;

  const _ItemCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.badge,
    this.badgeActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ListTile(
        leading: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.mediumGreen, size: 18),
        ),
        title: Text(
          title,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppColors.darkGreen),
        ),
        subtitle: Text(
          subtitle,
          style:
              const TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        trailing: badge != null
            ? Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeActive
                      ? AppColors.lightGreen
                      : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badge!,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: badgeActive
                        ? AppColors.mediumGreen
                        : Colors.orange.shade700,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _Empty(this.icon, this.title, this.subtitle);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _Err extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  const _Err(this.error, this.onRetry);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error.toString(),
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

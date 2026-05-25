// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_calendario_screen.dart
// Descripción  : Pantalla de calendario institucional para el rector.
//                Muestra los eventos en CalendarView y permite crear, editar
//                y eliminar eventos mediante diálogos modales.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, calendar_widgets, auth_cubit, rector_repository
// =============================================================================

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/calendar_widgets.dart';
import '../../../../shared/widgets/dashboard_widgets.dart' show friendlyError;
import '../../../auth/domain/auth_provider.dart';
import '../../data/rector_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _EventsState {}
class _EventsLoading extends _EventsState {}
class _EventsLoaded extends _EventsState {
  final List<CalendarEvent> events;
  _EventsLoaded(this.events);
}
class _EventsError extends _EventsState {
  final String msg;
  _EventsError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _EventsCubit extends Cubit<_EventsState> {
  final String instId;
  _EventsCubit(this.instId) : super(_EventsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final events = await rectorRepository.getEvents(instId);
      emit(_EventsLoaded(events));
    } catch (e) {
      emit(_EventsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_EventsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class RCalendarioScreen extends StatelessWidget {
  const RCalendarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _EventsCubit(instId),
      child: _RCalendarioView(instId: instId),
    );
  }
}

class _RCalendarioView extends StatelessWidget {
  final String instId;
  const _RCalendarioView({required this.instId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_EventsCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_EventsCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
          children: [
            Text('Calendario',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            const Text('Eventos institucionales',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _EventsLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _EventsError)
              _ErrorCard(message: friendlyError(Exception(state.msg)))
            else if (state is _EventsLoaded)
              CalendarView(
                events: state.events,
                accentColor: AppColors.mediumGreen,
                onEventEdit: (event) => showDialog(
                  context: context,
                  builder: (_) => _EventDialog(
                    institutionId: instId,
                    existing: event,
                    onCreated: () => context.read<_EventsCubit>().reload(),
                  ),
                ),
                onEventDelete: (event) async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Eliminar evento'),
                      content: Text('¿Eliminar "${event.title}"?'),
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
                  if (ok == true && context.mounted) {
                    await rectorRepository.deleteEvent(event.id);
                    if (context.mounted) context.read<_EventsCubit>().reload();
                  }
                },
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (_) => _EventDialog(
            institutionId: instId,
            onCreated: () => context.read<_EventsCubit>().reload(),
          ),
        ),
        backgroundColor: AppColors.mediumGreen,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ── Create / edit event dialog ────────────────────────────────────────────────

class _EventDialog extends StatefulWidget {
  final VoidCallback onCreated;
  final String institutionId;
  final CalendarEvent? existing;
  const _EventDialog({
    required this.onCreated,
    required this.institutionId,
    this.existing,
  });

  @override
  State<_EventDialog> createState() => _EventDialogState();
}

class _EventDialogState extends State<_EventDialog> {
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late String _type;
  DateTime? _startsAt;
  DateTime? _endsAt;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title    = TextEditingController(text: e?.title ?? '');
    _desc     = TextEditingController(text: e?.description ?? '');
    _type     = e?.type ?? 'INSTITUTIONAL';
    if (e != null && e.startsAt.isNotEmpty) _startsAt = DateTime.tryParse(e.startsAt);
    if (e != null && e.endsAt != null)      _endsAt   = DateTime.tryParse(e.endsAt!);
  }

  static const _types = {
    'INSTITUTIONAL': 'Institucional',
    'GRADE_DEADLINE': 'Cierre de notas',
    'PROGRAM': 'Acto / programa',
  };

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startsAt ?? DateTime.now())
        : (_endsAt ?? _startsAt ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startsAt = picked;
        if (_endsAt != null && _endsAt!.isBefore(picked)) _endsAt = null;
      } else {
        _endsAt = picked;
      }
    });
  }

  String _fmt(DateTime? d) => d == null
      ? 'Seleccionar'
      : '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String _toIso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _submit() async {
    final t = _title.text.trim();
    if (t.isEmpty) { setState(() => _error = 'El título es obligatorio'); return; }
    if (_startsAt == null) { setState(() => _error = 'La fecha de inicio es obligatoria'); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final data = {
        'title': t,
        'type': _type,
        'starts_at': _toIso(_startsAt!),
        if (_endsAt != null) 'ends_at': _toIso(_endsAt!),
        if (_desc.text.isNotEmpty) 'description': _desc.text.trim(),
        'institution': widget.institutionId,
      };
      if (widget.existing != null) {
        await rectorRepository.updateEvent(widget.existing!.id, data);
      } else {
        await rectorRepository.createEvent(data);
      }
      if (mounted) Navigator.pop(context);
      widget.onCreated();
    } on DioException catch (e) {
      final data = e.response?.data;
      String msg;
      if (data is Map) {
        msg = data['error']?.toString()
            ?? data['detail']?.toString()
            ?? data.values.first.toString();
      } else {
        msg = 'Error al guardar el evento (${e.response?.statusCode})';
      }
      setState(() { _loading = false; _error = msg; });
    } catch (ex) {
      setState(() { _loading = false; _error = 'Error inesperado.'; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.existing != null ? 'Editar evento' : 'Nuevo evento',
          style: const TextStyle(
              fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.darkGreen)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: 'Título *',
                labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.mediumGreen)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: InputDecoration(
                labelText: 'Tipo',
                labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
              items: _types.entries
                  .map((e) => DropdownMenuItem(
                      value: e.key,
                      child: Text(e.value, style: const TextStyle(fontSize: 13))))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 12),
            _DateButton(
              label: 'Inicio *',
              value: _fmt(_startsAt),
              hasValue: _startsAt != null,
              onTap: () => _pickDate(isStart: true),
            ),
            const SizedBox(height: 8),
            _DateButton(
              label: 'Fin (opcional)',
              value: _fmt(_endsAt),
              hasValue: _endsAt != null,
              onTap: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _desc,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Descripción (opcional)',
                labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.mediumGreen)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.mediumGreen),
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  width: 16, height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : Text(widget.existing != null ? 'Guardar' : 'Crear'),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  final String label;
  final String value;
  final bool hasValue;
  final VoidCallback onTap;
  const _DateButton({required this.label, required this.value,
      required this.hasValue, required this.onTap});

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        icon: Icon(Icons.calendar_today_outlined, size: 16,
            color: hasValue ? AppColors.mediumGreen : AppColors.textMuted),
        label: Text('$label: $value',
            style: TextStyle(fontSize: 12,
                color: hasValue ? AppColors.mediumGreen : AppColors.textMuted)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
              color: hasValue ? AppColors.mediumGreen : const Color(0xFFD0DDD0)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        onPressed: onTap,
      );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.red.shade50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.shade200)),
        child: Text(message, style: TextStyle(color: Colors.red.shade700)),
      );
}

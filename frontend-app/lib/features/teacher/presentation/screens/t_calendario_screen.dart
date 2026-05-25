// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_calendario_screen.dart
// Descripción  : Pantalla de calendario institucional para el docente. Muestra
//                los eventos en modo lectura usando CalendarView (solo consulta,
//                sin capacidad de crear o editar eventos).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, calendar_widgets, auth_cubit,
//                teacher_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/calendar_widgets.dart';
import '../../../../shared/widgets/dashboard_widgets.dart' show friendlyError;
import '../../../auth/domain/auth_provider.dart';
import '../../../rector/data/rector_repository.dart' show CalendarEvent;
import '../../data/teacher_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _TEventsState {}
class _TEventsLoading extends _TEventsState {}
class _TEventsLoaded extends _TEventsState {
  final List<CalendarEvent> events;
  _TEventsLoaded(this.events);
}
class _TEventsError extends _TEventsState {
  final String msg;
  _TEventsError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _TEventsCubit extends Cubit<_TEventsState> {
  final String instId;
  _TEventsCubit(this.instId) : super(_TEventsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final events = await teacherRepository.getEvents(instId);
      emit(_TEventsLoaded(events));
    } catch (e) {
      emit(_TEventsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_TEventsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class TCalendarioScreen extends StatelessWidget {
  const TCalendarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _TEventsCubit(instId),
      child: const _TCalendarioView(),
    );
  }
}

class _TCalendarioView extends StatelessWidget {
  const _TCalendarioView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_TEventsCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_TEventsCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('Calendario',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            const Text('Eventos institucionales',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _TEventsLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _TEventsError)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200)),
                child: Text(friendlyError(Exception(state.msg)),
                    style: TextStyle(color: Colors.red.shade700)),
              )
            else if (state is _TEventsLoaded)
              CalendarView(
                events: state.events,
                accentColor: AppColors.mediumGreen,
              ),
          ],
        ),
      ),
    );
  }
}

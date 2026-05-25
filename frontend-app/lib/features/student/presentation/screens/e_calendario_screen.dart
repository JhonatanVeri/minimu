// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_calendario_screen.dart
// Descripción  : Pantalla de calendario académico para el estudiante. Carga
//                los eventos institucionales y los muestra en el widget
//                compartido MinimulCalendar.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, calendar_widgets, auth_cubit,
//                student_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/calendar_widgets.dart';
import '../../../../shared/widgets/dashboard_widgets.dart' show friendlyError;
import '../../../auth/domain/auth_provider.dart';
import '../../../rector/data/rector_repository.dart' show CalendarEvent;
import '../../data/student_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _ECalState {}
class _ECalLoading extends _ECalState {}
class _ECalLoaded extends _ECalState {
  final List<CalendarEvent> events;
  _ECalLoaded(this.events);
}
class _ECalError extends _ECalState {
  final String msg;
  _ECalError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _ECalCubit extends Cubit<_ECalState> {
  final String instId;
  _ECalCubit(this.instId) : super(_ECalLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final events = await studentRepository.getEvents(instId);
      emit(_ECalLoaded(events));
    } catch (e) {
      emit(_ECalError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_ECalLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class ECalendarioScreen extends StatelessWidget {
  const ECalendarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _ECalCubit(instId),
      child: const _ECalView(),
    );
  }
}

class _ECalView extends StatelessWidget {
  const _ECalView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_ECalCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_ECalCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('Calendario',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            const Text('Eventos del período académico',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _ECalLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _ECalError)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200)),
                child: Text(friendlyError(Exception(state.msg)),
                    style: TextStyle(color: Colors.red.shade700)),
              )
            else if (state is _ECalLoaded)
              CalendarView(events: state.events, accentColor: AppColors.gold),
          ],
        ),
      ),
    );
  }
}

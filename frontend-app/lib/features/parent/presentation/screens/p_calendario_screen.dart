// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_calendario_screen.dart
// Descripción  : Pantalla de calendario académico para el rol padre/acudiente.
//                Carga los eventos institucionales y los renderiza en el widget
//                compartido MinimulCalendar.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, calendar_widgets, auth_cubit,
//                parent_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/calendar_widgets.dart';
import '../../../../shared/widgets/dashboard_widgets.dart' show friendlyError;
import '../../../auth/domain/auth_provider.dart';
import '../../../rector/data/rector_repository.dart' show CalendarEvent;
import '../../data/parent_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _PCalState {}
class _PCalLoading extends _PCalState {}
class _PCalLoaded extends _PCalState {
  final List<CalendarEvent> events;
  _PCalLoaded(this.events);
}
class _PCalError extends _PCalState {
  final String msg;
  _PCalError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _PCalCubit extends Cubit<_PCalState> {
  final String instId;
  _PCalCubit(this.instId) : super(_PCalLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final events = await parentRepository.getEvents(instId);
      emit(_PCalLoaded(events));
    } catch (e) {
      emit(_PCalError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_PCalLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class PCalendarioScreen extends StatelessWidget {
  const PCalendarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final instId = (context.read<AuthCubit>().state as AuthAuthenticated?)?.institutionId ?? '';
    return BlocProvider(
      create: (_) => _PCalCubit(instId),
      child: const _PCalView(),
    );
  }
}

class _PCalView extends StatelessWidget {
  const _PCalView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_PCalCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: RefreshIndicator(
        onRefresh: () => context.read<_PCalCubit>().reload(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Text('Calendario',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
            const Text('Eventos del período académico',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 20),
            if (state is _PCalLoading)
              const Center(child: CircularProgressIndicator())
            else if (state is _PCalError)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200)),
                child: Text(friendlyError(Exception(state.msg)),
                    style: TextStyle(color: Colors.red.shade700)),
              )
            else if (state is _PCalLoaded)
              CalendarView(events: state.events, accentColor: const Color(0xFF0891B2)),
          ],
        ),
      ),
    );
  }
}

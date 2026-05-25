// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_requests_screen.dart
// Descripción  : Pantalla de solicitudes de onboarding para el superadmin.
//                Filtra por estado (PENDING/APPROVED/REJECTED), muestra cada
//                solicitud en tarjetas expandibles y permite aprobar o rechazar.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, sa_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/sa_repository.dart';

// ── Estado ────────────────────────────────────────────────────────────────────
sealed class _RequestsState {}
class _RequestsLoading extends _RequestsState {}
class _RequestsLoaded extends _RequestsState {
  final List<InstitutionRequest> list;
  final String filter;
  _RequestsLoaded(this.list, this.filter);
}
class _RequestsError extends _RequestsState {
  final String msg;
  final String filter;
  _RequestsError(this.msg, this.filter);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _RequestsCubit extends Cubit<_RequestsState> {
  String _filter = 'PENDING';

  _RequestsCubit() : super(_RequestsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final list = await saRepositoryProvider.getRequests(status: _filter);
      emit(_RequestsLoaded(list, _filter));
    } catch (e) {
      emit(_RequestsError(e.toString(), _filter));
    }
  }

  Future<void> setFilter(String f) async {
    _filter = f;
    emit(_RequestsLoading());
    await _load();
  }

  Future<void> reload() async {
    emit(_RequestsLoading());
    await _load();
  }
}

class SaRequestsScreen extends StatelessWidget {
  const SaRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _RequestsCubit(),
      child: const _RequestsView(),
    );
  }
}

class _RequestsView extends StatelessWidget {
  const _RequestsView();

  String _filterLabel(String f) => switch (f) {
    'PENDING' => 'Pendientes',
    'APPROVED' => 'Aprobadas',
    'REJECTED' => 'Rechazadas',
    _ => f,
  };

  Color _filterColor(String f) => switch (f) {
    'PENDING' => AppColors.gold,
    'APPROVED' => AppColors.mediumGreen,
    'REJECTED' => Colors.red,
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_RequestsCubit>().state;
    final filter = switch (state) {
      _RequestsLoaded s => s.filter,
      _RequestsError s  => s.filter,
      _                 => 'PENDING',
    };

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Column(
        children: [
          // Filtros
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in ['PENDING', 'APPROVED', 'REJECTED'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(_filterLabel(f)),
                        selected: filter == f,
                        selectedColor: _filterColor(f).withAlpha(40),
                        checkmarkColor: _filterColor(f),
                        onSelected: (_) =>
                            context.read<_RequestsCubit>().setFilter(f),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Builder(builder: (context) {
              if (state is _RequestsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is _RequestsError) {
                return Center(child: Text('Error: ${state.msg}'));
              }
              final list = (state as _RequestsLoaded).list;
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      Text(
                        'No hay solicitudes ${_filterLabel(filter).toLowerCase()}',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async =>
                    context.read<_RequestsCubit>().reload(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _RequestCard(
                    request: list[i],
                    onReviewed: () =>
                        context.read<_RequestsCubit>().reload(),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatefulWidget {
  final InstitutionRequest request;
  final VoidCallback onReviewed;

  const _RequestCard({required this.request, required this.onReviewed});

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  bool _expanded = false;
  bool _loading = false;

  Future<void> _review(String action) async {
    if (action == 'reject') {
      final reason = await _askRejectionReason(context);
      if (reason == null || !mounted) return;
      await _doReview(action, rejectionReason: reason);
    } else {
      final confirm = await _confirmApprove(context);
      if (!confirm || !mounted) return;
      await _doReview(action);
    }
  }

  Future<void> _doReview(
    String action, {
    String? rejectionReason,
  }) async {
    setState(() => _loading = true);
    try {
      await saRepositoryProvider.reviewRequest(
        widget.request.id,
        action: action,
        rejectionReason: rejectionReason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            action == 'approve'
                ? 'Institución aprobada y creada correctamente'
                : 'Solicitud rechazada',
          ),
          backgroundColor:
              action == 'approve' ? AppColors.mediumGreen : Colors.red,
        ),
      );
      widget.onReviewed();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _askRejectionReason(BuildContext ctx) async {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Motivo de rechazo'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Describe el motivo del rechazo...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmApprove(BuildContext ctx) async {
    final result = await showDialog<bool>(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar aprobación'),
        content: Text(
          'Se creará la institución "${widget.request.institutionName}" '
          'y se enviará una contraseña temporal a ${widget.request.rectorEmail}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Aprobar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        children: [
          ListTile(
            onTap: () => setState(() => _expanded = !_expanded),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _statusColor(req.status).withAlpha(30),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.school_outlined,
                color: _statusColor(req.status),
              ),
            ),
            title: Text(
              req.institutionName,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
              ),
            ),
            subtitle: Text(
              '${req.rectorName} · ${req.city ?? req.country}',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatusBadge(status: req.status),
                const SizedBox(width: 4),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow('NIT', req.nit),
                  _InfoRow('Email rector', req.rectorEmail),
                  if (req.rectorPhone != null)
                    _InfoRow('Teléfono', req.rectorPhone!),
                  if (req.city != null) _InfoRow('Ciudad', req.city!),
                  _InfoRow('País', req.country),
                  if (req.rejectionReason != null)
                    _InfoRow('Motivo rechazo', req.rejectionReason!,
                        color: Colors.red.shade700),
                  if (req.isPending) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _loading
                                ? null
                                : () => _review('reject'),
                            icon: const Icon(Icons.close, size: 16),
                            label: const Text('Rechazar'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _loading
                                ? null
                                : () => _review('approve'),
                            icon: _loading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.check, size: 16),
                            label: const Text('Aprobar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String s) => switch (s) {
    'PENDING' => AppColors.gold,
    'APPROVED' => AppColors.mediumGreen,
    'REJECTED' => Colors.red,
    _ => AppColors.textMuted,
  };
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'PENDING' => ('Pendiente', AppColors.gold),
      'APPROVED' => ('Aprobada', AppColors.mediumGreen),
      'REJECTED' => ('Rechazada', Colors.red),
      _ => (status, AppColors.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const _InfoRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                color: color ?? AppColors.darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

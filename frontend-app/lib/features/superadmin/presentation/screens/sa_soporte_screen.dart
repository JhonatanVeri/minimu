// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_soporte_screen.dart
// Descripción  : Pantalla de gestión de tickets de soporte para el superadmin.
//                Muestra 4 pestañas (Todos, Abiertos, En progreso, Cerrados),
//                permite ver el detalle de cada ticket con polling de mensajes
//                y cambiar el estado de los tickets.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:async, flutter_bloc, app_theme, support_repository
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../support/data/support_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────
sealed class _TicketsState {}
class _TicketsLoading extends _TicketsState {}
class _TicketsLoaded extends _TicketsState {
  final List<SupportTicket> tickets;
  _TicketsLoaded(this.tickets);
}
class _TicketsError extends _TicketsState {
  final String msg;
  _TicketsError(this.msg);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _TicketsCubit extends Cubit<_TicketsState> {
  final String? status;
  _TicketsCubit(this.status) : super(_TicketsLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final tickets = await supportRepository.listTickets(status: status);
      emit(_TicketsLoaded(tickets));
    } catch (e) {
      emit(_TicketsError(e.toString()));
    }
  }

  Future<void> reload() async {
    emit(_TicketsLoading());
    await _load();
  }
}

// ── Screen ────────────────────────────────────────────────────────────────────
class SaSoporteScreen extends StatefulWidget {
  const SaSoporteScreen({super.key});

  @override
  State<SaSoporteScreen> createState() => _SaSoporteScreenState();
}

class _SaSoporteScreenState extends State<SaSoporteScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  static const _statuses = [null, 'OPEN', 'IN_PROGRESS', 'CLOSED'];
  static const _labels = ['Todos', 'Abiertos', 'En progreso', 'Cerrados'];
  late final List<_TicketsCubit> _cubits;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _cubits = _statuses.map((s) => _TicketsCubit(s)).toList();
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in _cubits) {
      c.close();
    }
    super.dispose();
  }

  void _reloadAll() {
    for (final c in _cubits) {
      c.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        title: const Text('Soporte', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: AppColors.gold,
          indicatorWeight: 3,
          labelStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          tabs: _labels.map((l) => Tab(text: l)).toList(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            tooltip: 'Actualizar',
            onPressed: _reloadAll,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabs,
        children: List.generate(
          _statuses.length,
          (i) => BlocProvider.value(
            value: _cubits[i],
            child: _TicketList(onRefreshAll: _reloadAll),
          ),
        ),
      ),
    );
  }
}

// ── Ticket list tab ───────────────────────────────────────────────────────────
class _TicketList extends StatelessWidget {
  final VoidCallback onRefreshAll;
  const _TicketList({required this.onRefreshAll});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<_TicketsCubit, _TicketsState>(
      builder: (context, state) {
        if (state is _TicketsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is _TicketsError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 36),
                const SizedBox(height: 8),
                Text(state.msg,
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 12)),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => context.read<_TicketsCubit>().reload(),
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }
        final tickets = (state as _TicketsLoaded).tickets;
        if (tickets.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox_outlined,
                    size: 48, color: AppColors.textMuted),
                SizedBox(height: 8),
                Text('Sin tickets',
                    style: TextStyle(color: AppColors.textMuted)),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () => context.read<_TicketsCubit>().reload(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: tickets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) =>
                _TicketTile(ticket: tickets[i], onRefreshAll: onRefreshAll),
          ),
        );
      },
    );
  }
}

class _TicketTile extends StatelessWidget {
  final SupportTicket ticket;
  final VoidCallback onRefreshAll;
  const _TicketTile({required this.ticket, required this.onRefreshAll});

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = _statusMeta(ticket.status);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE5EDE5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => _TicketDetailPage(
            ticketId: ticket.id,
            onRefreshAll: onRefreshAll,
          ),
        )),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.subject,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.darkGreen),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(label: statusLabel, color: statusColor),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text('${ticket.name} · ${ticket.email}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline,
                      size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text('${ticket.messageCount} mensajes',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                  const SizedBox(width: 12),
                  const Icon(Icons.schedule_outlined,
                      size: 12, color: AppColors.textMuted),
                  const SizedBox(width: 4),
                  Text(
                    _fmtDate(ticket.lastMessageAt ?? ticket.createdAt),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Detail / chat page ────────────────────────────────────────────────────────
class _TicketDetailPage extends StatefulWidget {
  final String ticketId;
  final VoidCallback onRefreshAll;
  const _TicketDetailPage(
      {required this.ticketId, required this.onRefreshAll});

  @override
  State<_TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<_TicketDetailPage> {
  SupportTicket? _ticket;
  bool _loading = true;
  bool _sending = false;
  Timer? _pollTimer;
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final t = await supportRepository.getTicket(widget.ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _loading = false;
      });
      _startPolling();
      _scrollToBottom();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) async {
      if (_ticket == null) return;
      try {
        final t = await supportRepository.getTicket(widget.ticketId);
        if (mounted) {
          setState(() => _ticket = t);
          _scrollToBottom();
        }
      } catch (_) {}
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _ticket == null) return;
    setState(() => _sending = true);
    try {
      await supportRepository.sendMessage(_ticket!.id, text);
      _msgCtrl.clear();
      final updated = await supportRepository.getTicket(_ticket!.id);
      if (!mounted) return;
      setState(() {
        _ticket = updated;
        _sending = false;
      });
      _scrollToBottom();
      widget.onRefreshAll();
    } catch (_) {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _changeStatus(String newStatus) async {
    if (_ticket == null) return;
    try {
      final updated =
          await supportRepository.updateStatus(_ticket!.id, newStatus);
      if (mounted) {
        setState(() => _ticket = updated);
        widget.onRefreshAll();
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_ticket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No se pudo cargar el ticket')),
      );
    }

    final ticket = _ticket!;
    final (_, statusColor) = _statusMeta(ticket.status);
    final isClosed = ticket.status == 'CLOSED';

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ticket.subject,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text('${ticket.name} · ${ticket.email}',
                style: const TextStyle(fontSize: 10, color: Colors.white70)),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Cambiar estado',
            icon: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withAlpha(40),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _statusMeta(ticket.status).$1,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: statusColor),
              ),
            ),
            onSelected: _changeStatus,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'OPEN', child: Text('Abierto')),
              PopupMenuItem(value: 'IN_PROGRESS', child: Text('En progreso')),
              PopupMenuItem(value: 'CLOSED', child: Text('Cerrado')),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ticket.messages.isEmpty
                ? const Center(
                    child: Text('Sin mensajes',
                        style: TextStyle(
                            color: AppColors.textMuted, fontSize: 13)))
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding:
                        const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: ticket.messages.length,
                    itemBuilder: (_, i) =>
                        _Bubble(msg: ticket.messages[i]),
                  ),
          ),
          const Divider(height: 1),
          if (isClosed)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline,
                      size: 14, color: Colors.grey.shade400),
                  const SizedBox(width: 6),
                  Text('Ticket cerrado',
                      style: TextStyle(
                          fontSize: 12, color: Colors.grey.shade500)),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: () => _changeStatus('OPEN'),
                    child: const Text('Reabrir',
                        style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            )
          else
            Padding(
              padding: EdgeInsets.fromLTRB(
                  12,
                  8,
                  12,
                  MediaQuery.of(context).viewInsets.bottom + 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      decoration: InputDecoration(
                        hintText: 'Responder como soporte…',
                        hintStyle: const TextStyle(
                            color: AppColors.textMuted, fontSize: 13),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                      ),
                      onSubmitted: (_) => _send(),
                      maxLines: null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: _sending ? null : _send,
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _sending
                            ? Colors.grey.shade300
                            : AppColors.darkGreen,
                        shape: BoxShape.circle,
                      ),
                      child: _sending
                          ? const Center(
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white),
                              ))
                          : const Icon(Icons.send_rounded,
                              color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
(String, Color) _statusMeta(String status) => switch (status) {
      'OPEN'        => ('Abierto', const Color(0xFF16A34A)),
      'IN_PROGRESS' => ('En progreso', AppColors.gold),
      'CLOSED'      => ('Cerrado', AppColors.textMuted),
      _             => ('Desconocido', AppColors.textMuted),
    };

String _fmtDate(String raw) {
  if (raw.length >= 16) return raw.substring(0, 16).replaceAll('T', ' ');
  return raw;
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color)),
    );
  }
}

class _Bubble extends StatelessWidget {
  final SupportMessage msg;
  const _Bubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isStaff = msg.isStaff;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isStaff ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isStaff) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: Colors.grey.shade100,
              child: Icon(Icons.person_outline,
                  size: 14, color: Colors.grey.shade500),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isStaff
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Text(
                  isStaff ? 'Soporte (tú)' : msg.senderName,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted),
                ),
                const SizedBox(height: 3),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isStaff ? AppColors.darkGreen : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isStaff ? 16 : 4),
                      bottomRight: Radius.circular(isStaff ? 4 : 16),
                    ),
                    border: isStaff
                        ? null
                        : Border.all(color: const Color(0xFFE5EDE5)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withAlpha(8),
                          blurRadius: 4,
                          offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Text(
                    msg.body,
                    style: TextStyle(
                        fontSize: 13,
                        color: isStaff
                            ? Colors.white
                            : AppColors.darkGreen,
                        height: 1.4),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _fmtDate(msg.sentAt),
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          if (isStaff) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.darkGreen.withAlpha(20),
              child: const Icon(Icons.support_agent_outlined,
                  size: 14, color: AppColors.darkGreen),
            ),
          ],
        ],
      ),
    );
  }
}

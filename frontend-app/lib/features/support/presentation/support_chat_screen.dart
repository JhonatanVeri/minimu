// =============================================================================
// Archivo      : lib/features/support/presentation/support_chat_screen.dart
// Descripción  : Widget de chat de soporte técnico accesible desde cualquier
//                pantalla mediante SupportFab (FloatingActionButton). Gestiona
//                la creación o reapertura de un ticket y muestra la conversación
//                con polling cada 6 segundos.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:async, flutter_bloc, shared_preferences, app_theme,
//                auth_cubit, support_repository
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/auth/domain/auth_cubit.dart';
import '../data/support_repository.dart';

const _kTicketKey = 'support_ticket_id';

// ── Entry point: floating button usable desde cualquier pantalla ──────────────

// -----------------------------------------------------------------------------
// Clase        : SupportFab
// Tipo         : StatelessWidget (botón de acción flotante)
// Descripción  : FAB verde que abre el SupportChatScreen en un ModalBottomSheet.
//                Puede colocarse en cualquier Scaffold del sistema para dar
//                acceso rápido al soporte técnico.
// Uso          : floatingActionButton: const SupportFab()
// -----------------------------------------------------------------------------
class SupportFab extends StatelessWidget {
  const SupportFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      heroTag: 'support_fab',
      backgroundColor: AppColors.darkGreen,
      foregroundColor: Colors.white,
      mini: true,
      tooltip: 'Soporte',
      onPressed: () => _openSupport(context),
      child: const Icon(Icons.support_agent_outlined, size: 20),
    );
  }

  static void openSupport(BuildContext context) => _openSupport(context);
}

void _openSupport(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const SupportChatScreen(),
  ));
}

// ── Main support screen ───────────────────────────────────────────────────────

class SupportChatScreen extends StatefulWidget {
  const SupportChatScreen({super.key});

  @override
  State<SupportChatScreen> createState() => _SupportChatScreenState();
}

class _SupportChatScreenState extends State<SupportChatScreen> {
  SupportTicket? _ticket;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  Timer? _pollTimer;

  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  // For anonymous users
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    final savedId = prefs.getString(_kTicketKey);

    if (savedId != null) {
      try {
        final ticket = await supportRepository.getTicket(savedId);
        if (!mounted) return;
        setState(() { _ticket = ticket; _loading = false; });
        _startPolling();
        return;
      } catch (_) {
        await prefs.remove(_kTicketKey);
      }
    }

    if (!mounted) return;
    setState(() { _loading = false; _showForm = true; });
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 6), (_) async {
      if (_ticket == null) return;
      try {
        final t = await supportRepository.getTicket(_ticket!.id);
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

  Future<void> _createTicket() async {
    final authState = context.read<AuthCubit>().state;
    final authUser = authState is AuthAuthenticated ? authState.user : null;
    final isLoggedIn = authUser != null;

    final name    = isLoggedIn ? authUser.name : _nameCtrl.text.trim();
    final email   = isLoggedIn ? authUser.email : _emailCtrl.text.trim();
    final subject = _subjectCtrl.text.trim();
    final body    = _msgCtrl.text.trim();

    if ((!isLoggedIn && (name.isEmpty || email.isEmpty)) ||
        subject.isEmpty || body.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }

    setState(() { _sending = true; _error = null; });
    try {
      final ticket = await supportRepository.createTicket(
        name: name,
        email: email,
        subject: subject,
        body: body,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTicketKey, ticket.id);
      _msgCtrl.clear();
      _subjectCtrl.clear();
      if (!mounted) return;
      setState(() { _ticket = ticket; _showForm = false; _sending = false; });
      _startPolling();
      _scrollToBottom();
    } catch (e) {
      if (mounted) setState(() { _sending = false; _error = e.toString(); });
    }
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
      setState(() { _ticket = updated; _sending = false; });
      _scrollToBottom();
    } catch (_) {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _newTicket() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTicketKey);
    _pollTimer?.cancel();
    setState(() { _ticket = null; _showForm = true; _error = null; });
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final isLoggedIn = authState is AuthAuthenticated;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Soporte MINIMU',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            Text('Estamos para ayudarte',
                style: TextStyle(fontSize: 11, color: Color(0xFFB0C4B0))),
          ],
        ),
        actions: [
          if (_ticket != null)
            TextButton(
              onPressed: _newTicket,
              child: const Text('Nuevo',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _showForm
              ? _buildForm(isLoggedIn)
              : _buildChat(),
    );
  }

  // ── Formulario de nuevo ticket ────────────────────────────────────────────

  Widget _buildForm(bool isLoggedIn) {
    final authState = context.read<AuthCubit>().state;
    final authUser = authState is AuthAuthenticated ? authState.user : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withAlpha(15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.mediumGreen.withAlpha(40)),
            ),
            child: Row(
              children: [
                Icon(Icons.support_agent_outlined,
                    color: AppColors.mediumGreen, size: 28),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('¿Necesitas ayuda?',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkGreen,
                              fontSize: 14)),
                      SizedBox(height: 3),
                      Text(
                        'Escríbenos aunque no tengas acceso a tu cuenta. '
                        'El equipo de soporte te responderá a tu correo.',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (!isLoggedIn) ...[
            _Field(ctrl: _nameCtrl, label: 'Tu nombre *', icon: Icons.person_outline),
            const SizedBox(height: 16),
            _Field(
              ctrl: _emailCtrl,
              label: 'Tu correo electrónico *',
              icon: Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
          ] else ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5EDE5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_outline,
                      size: 18, color: AppColors.textMuted),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(authUser?.name ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.darkGreen)),
                      Text(authUser?.email ?? '',
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          _Field(
            ctrl: _subjectCtrl,
            label: 'Asunto *',
            icon: Icons.subject_outlined,
            hint: 'ej: No puedo iniciar sesión',
          ),
          const SizedBox(height: 16),
          _Field(
            ctrl: _msgCtrl,
            label: 'Descripción del problema *',
            icon: Icons.message_outlined,
            maxLines: 4,
            hint: 'Cuéntanos con detalle qué pasó...',
          ),

          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!,
                style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],

          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _sending ? null : _createTicket,
              icon: _sending
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send_outlined, size: 18),
              label: const Text('Enviar mensaje de soporte'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Vista de chat ─────────────────────────────────────────────────────────

  Widget _buildChat() {
    final ticket = _ticket!;
    final isClosed = ticket.status == 'CLOSED';

    return Column(
      children: [
        // Ticket info bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          color: Colors.white,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ticket.subject,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.darkGreen),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${ticket.name} · ${ticket.email}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              _StatusBadge(status: ticket.status),
            ],
          ),
        ),
        const Divider(height: 1),

        // Messages
        Expanded(
          child: ticket.messages.isEmpty
              ? const Center(
                  child: Text('Sin mensajes aún',
                      style: TextStyle(
                          color: AppColors.textMuted, fontSize: 13)))
              : ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  itemCount: ticket.messages.length,
                  itemBuilder: (_, i) =>
                      _SupportBubble(msg: ticket.messages[i]),
                ),
        ),

        // Input or closed notice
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
                  onPressed: _newTicket,
                  child: const Text('Abrir uno nuevo',
                      style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: EdgeInsets.fromLTRB(
                12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: InputDecoration(
                      hintText: 'Escribe tu mensaje…',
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
                              width: 16, height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white)))
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ── Widgets helpers ───────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final IconData icon;
  final String? hint;
  final int maxLines;
  final TextInputType keyboard;

  const _Field({
    required this.ctrl,
    required this.label,
    required this.icon,
    this.hint,
    this.maxLines = 1,
    this.keyboard = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 18),
        filled: true,
        fillColor: Colors.white,
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE0E7E0))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.mediumGreen, width: 2)),
      ),
    );
  }
}

class _SupportBubble extends StatelessWidget {
  final SupportMessage msg;
  const _SupportBubble({required this.msg});

  @override
  Widget build(BuildContext context) {
    final isStaff = msg.isStaff;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isStaff ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isStaff) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.darkGreen.withAlpha(20),
              child: const Icon(Icons.support_agent_outlined,
                  size: 14, color: AppColors.darkGreen),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isStaff
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Text(
                  isStaff ? 'Soporte MINIMU' : msg.senderName,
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
                    color: isStaff
                        ? Colors.white
                        : AppColors.darkGreen,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isStaff ? 4 : 16),
                      bottomRight: Radius.circular(isStaff ? 16 : 4),
                    ),
                    border: isStaff
                        ? Border.all(color: const Color(0xFFE5EDE5))
                        : null,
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
                            ? AppColors.darkGreen
                            : Colors.white,
                        height: 1.4),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  msg.sentAt.length >= 16
                      ? msg.sentAt.substring(0, 16).replaceAll('T', ' ')
                      : msg.sentAt,
                  style: const TextStyle(
                      fontSize: 9, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      'OPEN'        => ('Abierto', const Color(0xFF16A34A)),
      'IN_PROGRESS' => ('En progreso', AppColors.gold),
      'CLOSED'      => ('Cerrado', AppColors.textMuted),
      _             => ('Desconocido', AppColors.textMuted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(20),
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

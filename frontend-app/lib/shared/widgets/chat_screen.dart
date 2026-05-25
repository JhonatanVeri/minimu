// =============================================================================
// Archivo      : lib/shared/widgets/chat_screen.dart
// Descripción  : Pantalla de chat reutilizable compartida por rector, docente,
//                estudiante y padre. Muestra un panel de conversaciones y un
//                panel de mensajes con diseño adaptativo: dos columnas en
//                escritorio y navegación master-detail en móvil. Refresca
//                mensajes cada 5 segundos mediante polling.
// Autor        : Jhonatan Felipe Vera Rico
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, chat_repository
// =============================================================================
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/domain/auth_cubit.dart';
import '../../features/chat/data/chat_repository.dart';

/// Pantalla de chat reutilizable para rector, docente, estudiante y padre.
/// [accentColor] define el color de las burbujas propias y el FAB.
class ChatShellScreen extends StatefulWidget {
  final String title;
  final Color accentColor;

  const ChatShellScreen({
    super.key,
    required this.title,
    required this.accentColor,
  });

  @override
  State<ChatShellScreen> createState() => _ChatShellScreenState();
}

class _ChatShellScreenState extends State<ChatShellScreen> {
  List<Conversation> _conversations = [];
  Conversation? _selected;
  List<ChatMessage> _messages = [];
  bool _loadingConvs = true;
  bool _loadingMsgs = false;
  String _myId = '';
  String _convQuery = '';
  Timer? _pollTimer;
  Timer? _convPollTimer;
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _convSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    _myId = authState is AuthAuthenticated ? authState.user.id : '';
    _loadConversations();
    // Auto-refresh conversations every 8 s so new chats from others appear
    _convPollTimer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => _silentRefreshConversations(),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _convPollTimer?.cancel();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _convSearchCtrl.dispose();
    super.dispose();
  }

  Future<void> _silentRefreshConversations() async {
    try {
      final convs = await chatRepository.getConversations(_myId);
      if (!mounted) return;
      setState(() => _conversations = convs);
    } catch (_) {}
  }

  List<Conversation> get _filteredConversations {
    if (_convQuery.isEmpty) return _conversations;
    final q = _convQuery.toLowerCase();
    return _conversations
        .where((c) => c.participantName.toLowerCase().contains(q))
        .toList();
  }

  Future<void> _loadConversations() async {
    setState(() => _loadingConvs = true);
    try {
      final convs = await chatRepository.getConversations(_myId);
      if (!mounted) return;
      setState(() {
        _conversations = convs;
        _loadingConvs = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingConvs = false);
    }
  }

  void _selectConversation(Conversation conv) {
    _pollTimer?.cancel();
    setState(() {
      _selected = conv;
      _messages = [];
    });
    _loadMessages();
    _pollTimer =
        Timer.periodic(const Duration(seconds: 5), (_) => _loadMessages());
  }

  Future<void> _loadMessages() async {
    if (_selected == null) return;
    if (_messages.isEmpty) setState(() => _loadingMsgs = true);
    try {
      final msgs = await chatRepository.getMessages(_selected!.id, _myId);
      if (!mounted) return;
      setState(() {
        _messages = msgs;
        _loadingMsgs = false;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMsgs = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _selected == null) return;
    _msgCtrl.clear();
    try {
      await chatRepository.sendMessage(_selected!.id, text);
      _loadMessages();
    } catch (_) {}
  }

  void _back() {
    _pollTimer?.cancel();
    setState(() {
      _selected = null;
      _messages = [];
    });
  }

  Future<void> _showNewConversationDialog() async {
    final authState = context.read<AuthCubit>().state;
    final instId = authState is AuthAuthenticated ? authState.institutionId ?? '' : '';

    final conv = await showDialog<Conversation>(
      context: context,
      builder: (_) => _NewConversationDialog(
        myId: _myId,
        institutionId: instId,
        accentColor: widget.accentColor,
      ),
    );

    if (conv != null && mounted) {
      await _loadConversations();
      final found = _conversations.where((c) => c.id == conv.id).firstOrNull;
      _selectConversation(found ?? conv);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;

    if (isWide) return _buildWide();
    if (_selected != null) return _buildMessageView();
    return _buildConversationList();
  }

  // ── Desktop: dos paneles ──────────────────────────────────────────────────

  Widget _buildWide() {
    return Row(
      children: [
        SizedBox(
          width: 300,
          child: _ConversationPanel(
            title: widget.title,
            conversations: _filteredConversations,
            loading: _loadingConvs,
            selected: _selected,
            accentColor: widget.accentColor,
            onSelect: _selectConversation,
            onRefresh: _loadConversations,
            onNewConversation: _showNewConversationDialog,
            searchController: _convSearchCtrl,
            onQueryChanged: (q) => setState(() => _convQuery = q),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: _selected == null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          size: 56,
                          color: widget.accentColor.withValues(alpha: 0.3)),
                      const SizedBox(height: 12),
                      const Text('Selecciona una conversación',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 14)),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: _showNewConversationDialog,
                        icon: Icon(Icons.add,
                            color: widget.accentColor, size: 16),
                        label: Text('Nueva conversación',
                            style: TextStyle(
                                color: widget.accentColor, fontSize: 13)),
                      ),
                    ],
                  ),
                )
              : _buildMessageView(showBack: false),
        ),
      ],
    );
  }

  // ── Mobile: lista de conversaciones ──────────────────────────────────────

  Widget _buildConversationList() {
    return _ConversationPanel(
      title: widget.title,
      conversations: _filteredConversations,
      loading: _loadingConvs,
      selected: _selected,
      accentColor: widget.accentColor,
      onSelect: _selectConversation,
      onRefresh: _loadConversations,
      onNewConversation: _showNewConversationDialog,
      searchController: _convSearchCtrl,
      onQueryChanged: (q) => setState(() => _convQuery = q),
    );
  }

  // ── Vista de mensajes ─────────────────────────────────────────────────────

  Widget _buildMessageView({bool showBack = true}) {
    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              if (showBack) ...[
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                  onPressed: _back,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
              ],
              CircleAvatar(
                radius: 18,
                backgroundColor: widget.accentColor.withValues(alpha: 0.15),
                child: Text(
                  _selected!.participantName.isNotEmpty
                      ? _selected!.participantName[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                      color: widget.accentColor,
                      fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_selected!.participantName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppColors.darkGreen)),
                    if (_selected!.participantRole.isNotEmpty)
                      Text(_selected!.participantRole,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),

        // Messages
        Expanded(
          child: _loadingMsgs
              ? Center(
                  child: CircularProgressIndicator(color: widget.accentColor))
              : _messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.chat_outlined,
                              size: 40,
                              color: widget.accentColor.withValues(alpha: 0.3)),
                          const SizedBox(height: 10),
                          const Text('Aún no hay mensajes',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 13)),
                          const SizedBox(height: 4),
                          const Text('Sé el primero en escribir',
                              style: TextStyle(
                                  color: AppColors.textMuted, fontSize: 11)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      itemCount: _messages.length,
                      itemBuilder: (_, i) =>
                          _Bubble(msg: _messages[i], accent: widget.accentColor),
                    ),
        ),

        // Input
        const Divider(height: 1),
        Padding(
          padding: EdgeInsets.fromLTRB(
              12, 8, 12, MediaQuery.of(context).viewInsets.bottom + 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  decoration: InputDecoration(
                    hintText: 'Escribe un mensaje…',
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
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _sendMessage,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: widget.accentColor, shape: BoxShape.circle),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Conversation list panel ───────────────────────────────────────────────────

class _ConversationPanel extends StatelessWidget {
  final String title;
  final List<Conversation> conversations;
  final bool loading;
  final Conversation? selected;
  final Color accentColor;
  final ValueChanged<Conversation> onSelect;
  final VoidCallback onRefresh;
  final VoidCallback? onNewConversation;
  final TextEditingController searchController;
  final ValueChanged<String> onQueryChanged;

  const _ConversationPanel({
    required this.title,
    required this.conversations,
    required this.loading,
    required this.selected,
    required this.accentColor,
    required this.onSelect,
    required this.onRefresh,
    required this.searchController,
    required this.onQueryChanged,
    this.onNewConversation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgPage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AppColors.darkGreen)),
                      const Text('Mensajería interna',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh_outlined,
                      color: AppColors.textMuted, size: 20),
                  onPressed: onRefresh,
                ),
                if (onNewConversation != null)
                  IconButton(
                    icon: Icon(Icons.edit_outlined,
                        color: accentColor, size: 22),
                    tooltip: 'Nueva conversación',
                    onPressed: onNewConversation,
                  ),
              ],
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TextField(
              controller: searchController,
              onChanged: onQueryChanged,
              decoration: InputDecoration(
                hintText: 'Buscar conversación…',
                hintStyle:
                    const TextStyle(color: AppColors.textMuted, fontSize: 13),
                prefixIcon: const Icon(Icons.search,
                    size: 18, color: AppColors.textMuted),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                isDense: true,
              ),
            ),
          ),

          Expanded(
            child: loading
                ? Center(
                    child: CircularProgressIndicator(color: accentColor))
                : conversations.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.chat_bubble_outline,
                                size: 48,
                                color: accentColor.withValues(alpha: 0.3)),
                            const SizedBox(height: 12),
                            const Text('Sin conversaciones',
                                style: TextStyle(
                                    color: AppColors.textMuted, fontSize: 14)),
                            const SizedBox(height: 6),
                            if (onNewConversation != null)
                              TextButton.icon(
                                onPressed: onNewConversation,
                                icon: Icon(Icons.add,
                                    color: accentColor, size: 16),
                                label: Text('Iniciar conversación',
                                    style: TextStyle(
                                        color: accentColor, fontSize: 13)),
                              ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        itemCount: conversations.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 4),
                        itemBuilder: (_, i) {
                          final c = conversations[i];
                          final isActive = selected?.id == c.id;
                          return Material(
                            color: isActive
                                ? accentColor.withValues(alpha: 0.1)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => onSelect(c),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 20,
                                      backgroundColor:
                                          accentColor.withValues(alpha: 0.15),
                                      child: Text(
                                        c.participantName.isNotEmpty
                                            ? c.participantName[0]
                                                .toUpperCase()
                                            : '?',
                                        style: TextStyle(
                                            color: accentColor,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(c.participantName,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                  color: AppColors.darkGreen)),
                                          if (c.lastMessage != null)
                                            Text(c.lastMessage!,
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors.textMuted),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    if (c.unreadCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                            color: accentColor,
                                            borderRadius:
                                                BorderRadius.circular(10)),
                                        child: Text('${c.unreadCount}',
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// ── New Conversation Dialog ───────────────────────────────────────────────────

class _NewConversationDialog extends StatefulWidget {
  final String myId;
  final String institutionId;
  final Color accentColor;

  const _NewConversationDialog({
    required this.myId,
    required this.institutionId,
    required this.accentColor,
  });

  @override
  State<_NewConversationDialog> createState() => _NewConversationDialogState();
}

class _NewConversationDialogState extends State<_NewConversationDialog> {
  List<ChatUser> _users = [];
  bool _loading = true;
  bool _starting = false;
  String _query = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      final users =
          await chatRepository.getInstitutionUsers(widget.institutionId);
      if (!mounted) return;
      setState(() {
        _users = users.where((u) => u.id != widget.myId).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Error al cargar usuarios';
        });
      }
    }
  }

  List<ChatUser> get _filtered {
    if (_query.isEmpty) return _users;
    final q = _query.toLowerCase();
    return _users.where((u) => u.name.toLowerCase().contains(q)).toList();
  }

  Future<void> _start(ChatUser user) async {
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final conv = await chatRepository.startConversation(
          widget.myId, user.id, widget.institutionId);
      if (mounted) Navigator.pop(context, conv);
    } catch (_) {
      if (mounted) {
        setState(() {
          _starting = false;
          _error = 'No se pudo iniciar la conversación';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding:
          const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: SizedBox(
        width: 400,
        height: 500,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 8, 0),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Nueva conversación',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: AppColors.darkGreen)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Search field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Buscar persona por nombre…',
                  hintStyle: const TextStyle(
                      color: AppColors.textMuted, fontSize: 13),
                  prefixIcon: const Icon(Icons.search,
                      size: 18, color: AppColors.textMuted),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  isDense: true,
                ),
              ),
            ),

            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Text(_error!,
                    style:
                        const TextStyle(color: Colors.red, fontSize: 12)),
              ),

            // User list
            Expanded(
              child: (_loading || _starting)
                  ? Center(
                      child: CircularProgressIndicator(
                          color: widget.accentColor))
                  : _filtered.isEmpty
                      ? Center(
                          child: Text(
                            _query.isEmpty
                                ? 'Sin usuarios disponibles'
                                : 'Sin resultados para "$_query"',
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 13),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) {
                            final u = _filtered[i];
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    widget.accentColor.withValues(alpha: 0.15),
                                child: Text(
                                  u.name.isNotEmpty
                                      ? u.name[0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                      color: widget.accentColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13),
                                ),
                              ),
                              title: Text(u.name,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.darkGreen)),
                              subtitle: Text(u.role,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted)),
                              onTap: () => _start(u),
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

// ── Message bubble ────────────────────────────────────────────────────────────

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  final Color accent;
  const _Bubble({required this.msg, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            msg.isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.isMine) ...[
            CircleAvatar(
              radius: 14,
              backgroundColor: const Color(0xFFE5EDE5),
              child: Text(
                msg.senderName.isNotEmpty
                    ? msg.senderName[0].toUpperCase()
                    : '?',
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkGreen),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: msg.isMine ? accent : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(msg.isMine ? 16 : 4),
                  bottomRight: Radius.circular(msg.isMine ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Text(
                msg.content,
                style: TextStyle(
                    fontSize: 13,
                    color: msg.isMine ? Colors.white : AppColors.darkGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

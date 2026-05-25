// =============================================================================
// Archivo      : lib/features/chat/data/chat_repository.dart
// Descripción  : Repositorio de datos para el módulo de mensajería directa.
//                Gestiona conversaciones (lista, crear) y mensajes (leer,
//                enviar) entre usuarios de una misma institución.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dio_client
// =============================================================================

import '../../../core/network/dio_client.dart';

// -----------------------------------------------------------------------------
// Clase        : ChatUser
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa un usuario disponible para iniciar una conversación
//                de chat dentro de la misma institución.
// Atributos    : id   — UUID del usuario
//                name — nombre completo
//                role — etiqueta de rol en español
// -----------------------------------------------------------------------------
class ChatUser {
  final String id;
  final String name;
  final String role;

  const ChatUser({required this.id, required this.name, required this.role});
}

// -----------------------------------------------------------------------------
// Clase        : Conversation
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa una conversación directa entre dos usuarios.
//                Se construye desde la respuesta del backend usando fromJsonWithMyId
//                para determinar quién es el "otro" participante.
// Atributos    : id              — UUID de la conversación
//                participantName — nombre del otro participante
//                participantRole — rol del otro participante (vacío si no disponible)
//                lastMessage     — texto del último mensaje (opcional)
//                lastAt          — timestamp del último mensaje (opcional)
//                unreadCount     — número de mensajes no leídos
// -----------------------------------------------------------------------------
class Conversation {
  final String id;
  final String participantName;
  final String participantRole;
  final String? lastMessage;
  final String? lastAt;
  final int unreadCount;

  const Conversation({
    required this.id,
    required this.participantName,
    required this.participantRole,
    this.lastMessage,
    this.lastAt,
    this.unreadCount = 0,
  });

  // Backend returns: id, institution, user_a, user_a_name, user_b, user_b_name,
  // created_at, last_message_at — no 'participant' concept.
  // We derive the "other" participant by comparing user IDs with myId.
  factory Conversation.fromJsonWithMyId(Map<String, dynamic> j, String myId) {
    final userAId = (j['user_a'] ?? '') as String;
    final userAName = (j['user_a_name'] ?? '') as String;
    final userBName = (j['user_b_name'] ?? '') as String;
    final participantName = userAId == myId ? userBName : userAName;
    return Conversation(
      id: (j['id'] ?? '') as String,
      participantName: participantName.isNotEmpty ? participantName : 'Usuario',
      participantRole: '',
      lastMessage: j['last_message_body'] as String?,
      lastAt: j['last_message_at'] as String?,
      unreadCount: 0,
    );
  }
}

// -----------------------------------------------------------------------------
// Clase        : ChatMessage
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa un mensaje dentro de una conversación directa.
//                El campo isMine se computa comparando senderId con myId.
// Atributos    : id         — UUID del mensaje
//                senderId   — UUID del remitente
//                senderName — nombre del remitente
//                content    — texto del mensaje
//                sentAt     — timestamp de envío (ISO 8601)
//                isMine     — true si el remitente es el usuario actual
// -----------------------------------------------------------------------------
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final String sentAt;
  final bool isMine;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.sentAt,
    required this.isMine,
  });

  // Backend DirectMessage fields: id, conversation, sender, sender_name, body,
  // is_deleted, edited_at, sent_at, expires_at
  factory ChatMessage.fromJson(Map<String, dynamic> j, String myId) =>
      ChatMessage(
        id: (j['id'] ?? '') as String,
        senderId: (j['sender'] ?? '') as String,
        senderName: (j['sender_name'] ?? '') as String,
        content: (j['body'] ?? '') as String,
        sentAt: (j['sent_at'] ?? '') as String,
        isMine: (j['sender'] ?? '') == myId,
      );
}

// -----------------------------------------------------------------------------
// Clase        : ChatRepository
// Tipo         : Repositorio de datos
// Descripción  : Encapsula las llamadas al API de chat. Provee métodos para
//                listar conversaciones, obtener mensajes, enviar y crear
//                conversaciones. También lista todos los usuarios de la
//                institución (staff + estudiantes) para iniciar chats.
// Atributos    : (sin estado — usa la instancia global `dio`)
// Uso          : chatRepository.getConversations(myId)
// -----------------------------------------------------------------------------
class ChatRepository {
  Future<List<Conversation>> getConversations(String myId) async {
    final res = await dio.get('/chat/conversations/');
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map((j) => Conversation.fromJsonWithMyId(j, myId))
        .toList();
  }

  Future<List<ChatMessage>> getMessages(
      String conversationId, String myId) async {
    final res =
        await dio.get('/chat/conversations/$conversationId/messages/');
    final list = res.data is List ? res.data as List : [];
    return list
        .cast<Map<String, dynamic>>()
        .map((j) => ChatMessage.fromJson(j, myId))
        .toList();
  }

  Future<void> sendMessage(String conversationId, String content) async {
    await dio.post(
      '/chat/conversations/$conversationId/messages/',
      data: {'body': content},
    );
  }

  Future<Conversation> startConversation(
      String myId, String participantId, String institutionId) async {
    final sorted = ([myId, participantId]..sort());
    final res = await dio.post('/chat/conversations/', data: {
      'user_a': sorted[0],
      'user_b': sorted[1],
      'institution': institutionId,
    });
    return Conversation.fromJsonWithMyId(
        res.data as Map<String, dynamic>, myId);
  }

  Future<List<ChatUser>> getInstitutionUsers(String institutionId) async {
    final results = await Future.wait([
      dio.get('/institutions/staff/',
          queryParameters: {'institution_id': institutionId}),
      dio.get('/students/',
          queryParameters: {'institution_id': institutionId}),
    ]);

    final users = <ChatUser>[];

    final staffList = results[0].data is List ? results[0].data as List : [];
    for (final s in staffList.cast<Map<String, dynamic>>()) {
      final uid = (s['user'] ?? s['id'] ?? '') as String;
      if (uid.isEmpty) continue;
      users.add(ChatUser(
        id: uid,
        name: (s['user_name'] ?? s['name'] ?? '') as String,
        role: _roleLabel((s['role'] ?? '') as String),
      ));
    }

    final raw = results[1].data;
    final studentList =
        raw is List ? raw : (raw as Map?)?['results'] as List? ?? [];
    for (final s in studentList.cast<Map<String, dynamic>>()) {
      final uid = (s['user'] ?? '') as String;
      if (uid.isEmpty) continue;
      users.add(ChatUser(
        id: uid,
        name: (s['name'] ?? '') as String,
        role: 'Estudiante',
      ));
    }

    return users;
  }

  String _roleLabel(String role) => switch (role) {
        'RECTOR'   => 'Rector',
        'ADMIN'    => 'Administrativo',
        'DIRECTOR' => 'Director',
        'TEACHER'  => 'Docente',
        _          => role,
      };
}

final chatRepository = ChatRepository();

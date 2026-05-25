// =============================================================================
// Archivo      : lib/features/support/data/support_repository.dart
// Descripción  : Repositorio de datos para el módulo de soporte. Gestiona
//                tickets de soporte (crear, listar, actualizar estado) y los
//                mensajes internos de cada ticket (leer, enviar).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dio_client, api_constants
// =============================================================================

import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';

// -----------------------------------------------------------------------------
// Clase        : SupportTicket
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa un ticket de soporte técnico. Incluye información
//                del solicitante, estado del ticket y sus mensajes asociados.
// Atributos    : id           — UUID del ticket
//                name         — nombre del solicitante
//                email        — email del solicitante
//                subject      — asunto/descripción del problema
//                status       — 'OPEN' | 'IN_PROGRESS' | 'CLOSED'
//                createdAt    — timestamp de creación (ISO 8601)
//                messageCount — número de mensajes en el ticket
//                lastMessageAt — timestamp del último mensaje (opcional)
//                messages     — lista de SupportMessage del ticket
// -----------------------------------------------------------------------------
class SupportTicket {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String status;
  final String createdAt;
  final int messageCount;
  final String? lastMessageAt;
  final List<SupportMessage> messages;

  const SupportTicket({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.status,
    required this.createdAt,
    required this.messageCount,
    this.lastMessageAt,
    this.messages = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> j) => SupportTicket(
        id: (j['id'] ?? '') as String,
        name: (j['name'] ?? '') as String,
        email: (j['email'] ?? '') as String,
        subject: (j['subject'] ?? '') as String,
        status: (j['status'] ?? 'OPEN') as String,
        createdAt: (j['created_at'] ?? '') as String,
        messageCount: (j['message_count'] ?? 0) as int,
        lastMessageAt: j['last_message_at'] as String?,
        messages: (j['messages'] as List? ?? [])
            .cast<Map<String, dynamic>>()
            .map(SupportMessage.fromJson)
            .toList(),
      );
}

// -----------------------------------------------------------------------------
// Clase        : SupportMessage
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa un mensaje dentro de un ticket de soporte.
//                isStaff diferencia mensajes del equipo de soporte de los
//                del usuario para el estilo de burbuja en la UI.
// Atributos    : id         — UUID del mensaje
//                senderName — nombre del remitente
//                isStaff    — true si el remitente es personal de soporte
//                body       — texto del mensaje
//                sentAt     — timestamp de envío (ISO 8601)
// -----------------------------------------------------------------------------
class SupportMessage {
  final String id;
  final String senderName;
  final bool isStaff;
  final String body;
  final String sentAt;

  const SupportMessage({
    required this.id,
    required this.senderName,
    required this.isStaff,
    required this.body,
    required this.sentAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> j) => SupportMessage(
        id: (j['id'] ?? '') as String,
        senderName: (j['sender_name'] ?? '') as String,
        isStaff: (j['is_staff'] ?? false) as bool,
        body: (j['body'] ?? '') as String,
        sentAt: (j['sent_at'] ?? '') as String,
      );
}

// -----------------------------------------------------------------------------
// Clase        : SupportRepository
// Tipo         : Repositorio de datos
// Descripción  : Encapsula las llamadas al API de soporte técnico. Provee
//                métodos para crear tickets, obtener un ticket con sus
//                mensajes, enviar mensajes y cambiar el estado de un ticket.
// Atributos    : (sin estado — usa la instancia global `dio`)
// Uso          : supportRepository.createTicket(name: ..., email: ..., ...)
// -----------------------------------------------------------------------------
class SupportRepository {
  Future<SupportTicket> createTicket({
    required String name,
    required String email,
    required String subject,
    required String body,
  }) async {
    final res = await dio.post(ApiConstants.supportTickets, data: {
      'name': name,
      'email': email,
      'subject': subject,
      'body': body,
    });
    return SupportTicket.fromJson(res.data as Map<String, dynamic>);
  }

  Future<SupportTicket> getTicket(String ticketId) async {
    final res = await dio.get('${ApiConstants.supportTickets}$ticketId/');
    return SupportTicket.fromJson(res.data as Map<String, dynamic>);
  }

  Future<SupportMessage> sendMessage(String ticketId, String body) async {
    final res = await dio.post(
      '${ApiConstants.supportTickets}$ticketId/messages/',
      data: {'body': body},
    );
    return SupportMessage.fromJson(res.data as Map<String, dynamic>);
  }

  Future<List<SupportTicket>> listTickets({String? status}) async {
    final res = await dio.get(ApiConstants.supportTickets,
        queryParameters: {if (status != null) 'status': status});
    final list = res.data is List ? res.data as List : [];
    return list.cast<Map<String, dynamic>>().map(SupportTicket.fromJson).toList();
  }

  Future<SupportTicket> updateStatus(String ticketId, String status) async {
    final res = await dio.patch(
      '${ApiConstants.supportTickets}$ticketId/',
      data: {'status': status},
    );
    return SupportTicket.fromJson(res.data as Map<String, dynamic>);
  }
}

final supportRepository = SupportRepository();

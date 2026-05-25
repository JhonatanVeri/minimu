// =============================================================================
// Archivo      : lib/features/notifications/notifications_screen.dart
// Descripción  : Pantalla de notificaciones institucionales compartida por
//                todos los roles. Obtiene las notificaciones del API, las
//                agrupa por tipo y las muestra en tarjetas con ícono y fecha.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, dio_client
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../core/network/dio_client.dart';

// -----------------------------------------------------------------------------
// Clase        : AppNotification
// Tipo         : Modelo de datos (inmutable)
// Descripción  : Representa una notificación del sistema. El payload contiene
//                información adicional según el tipo de notificación.
// Atributos    : id      — UUID de la notificación
//                type    — tipo (ej. 'GRADE_PUBLISHED', 'EVENT_REMINDER')
//                payload — datos extra como Map<String, dynamic>
//                success — si la notificación fue entregada correctamente
//                sentAt  — timestamp ISO 8601 de envío
// -----------------------------------------------------------------------------
// Backend model: id, type, payload (JSON), success, sent_at, recipient, institution
class AppNotification {
  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final bool success;
  final String sentAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.payload,
    required this.success,
    required this.sentAt,
  });

  // UI aliases
  bool get read => success;
  String get createdAt => sentAt;

  String get title => _titleForType(type);
  String get body {
    final msg = payload['message'] ?? payload['email'] ?? '';
    return msg.toString();
  }

  static String _titleForType(String type) => switch (type) {
        'USER_CREATED'       => 'Usuario creado',
        'CREDENTIALS_SENT'   => 'Credenciales enviadas',
        'GRADE_PUBLISHED'    => 'Nota publicada',
        _                    => 'Notificación',
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) {
    final raw = j['payload'];
    final payload = raw is Map<String, dynamic>
        ? raw
        : <String, dynamic>{};
    return AppNotification(
      id: (j['id'] ?? '') as String,
      type: (j['type'] ?? '') as String,
      payload: payload,
      success: (j['success'] ?? true) as bool,
      sentAt: (j['sent_at'] ?? '') as String,
    );
  }
}

// ── Estado ────────────────────────────────────────────────────────────────────
sealed class _NotifState {}
class _NotifLoading extends _NotifState {}
class _NotifLoaded extends _NotifState {
  final List<AppNotification> notifications;
  _NotifLoaded(this.notifications);
}

// ── Cubit ─────────────────────────────────────────────────────────────────────
class _NotifCubit extends Cubit<_NotifState> {
  _NotifCubit() : super(_NotifLoading()) { _load(); }

  Future<void> _load() async {
    try {
      final res = await dio.get('/notifications/');
      final list = res.data is List
          ? res.data as List
          : (res.data as Map?)?['results'] as List? ?? [];
      emit(_NotifLoaded(
        list.cast<Map<String, dynamic>>().map(AppNotification.fromJson).toList(),
      ));
    } catch (_) {
      emit(_NotifLoaded([]));
    }
  }

  Future<void> reload() async { emit(_NotifLoading()); await _load(); }
}

// -----------------------------------------------------------------------------
// Clase        : NotificationsScreen
// Tipo         : StatelessWidget (pantalla compartida)
// Descripción  : Lista las notificaciones del usuario autenticado usando
//                _NotifCubit. Permite refrescar manualmente y muestra estado
//                vacío cuando no hay notificaciones.
// Uso          : GoRoute(path: '/.../notifications', builder: (_, _) => const NotificationsScreen())
// -----------------------------------------------------------------------------
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _NotifCubit(),
      child: const _NotifView(),
    );
  }
}

class _NotifView extends StatelessWidget {
  const _NotifView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<_NotifCubit>().state;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: const Text('Notificaciones'),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.read<_NotifCubit>().reload(),
            child: const Text('Actualizar',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ],
      ),
      body: Builder(builder: (context) {
        if (state is _NotifLoading) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.mediumGreen));
        }
        if (state is! _NotifLoaded) {
          return _Empty(
            icon: Icons.wifi_off_outlined,
            label: 'No se pudo cargar',
            sub: 'Verifica tu conexión',
          );
        }
        final notifications = state.notifications;
        if (notifications.isEmpty) {
          return _Empty(
            icon: Icons.notifications_none_outlined,
            label: 'Sin notificaciones',
            sub: 'Estás al día ✓',
          );
        }
        return RefreshIndicator(
          color: AppColors.mediumGreen,
          onRefresh: () async => context.read<_NotifCubit>().reload(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: notifications.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _NotifCard(notif: notifications[i]),
          ),
        );
      }),
    );
  }
}

class _NotifCard extends StatelessWidget {
  final AppNotification notif;
  const _NotifCard({required this.notif});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.read ? Colors.white : const Color(0xFFF0F7EB),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: notif.read
                ? const Color(0xFFE5EDE5)
                : AppColors.mediumGreen.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: notif.read
                    ? const Color(0xFFF0F0F0)
                    : AppColors.mediumGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                notif.read
                    ? Icons.notifications_none_outlined
                    : Icons.notifications_active_outlined,
                size: 20,
                color: notif.read
                    ? AppColors.textMuted
                    : AppColors.mediumGreen,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(notif.title,
                            style: TextStyle(
                                fontWeight: notif.read
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                fontSize: 14,
                                color: AppColors.darkGreen)),
                      ),
                      if (!notif.read)
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                              color: AppColors.mediumGreen,
                              shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  if (notif.body.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(notif.body,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                  if (notif.createdAt.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(notif.createdAt,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textMuted)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  const _Empty({required this.icon, required this.label, required this.sub});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: AppColors.darkGreen)),
            const SizedBox(height: 4),
            Text(sub,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
      );
}

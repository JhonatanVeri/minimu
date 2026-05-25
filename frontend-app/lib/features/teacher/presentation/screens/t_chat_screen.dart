// =============================================================================
// Archivo      : lib/features/teacher/presentation/screens/t_chat_screen.dart
// Descripción  : Pantalla de chat del docente. Delega la interfaz de mensajería
//                al widget compartido ChatShellScreen con el color de acento
//                cyan del módulo docente.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : app_theme, chat_screen (shared)
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../shared/widgets/chat_screen.dart';
import '../../../../core/theme/app_theme.dart';

// -----------------------------------------------------------------------------
// Clase        : TChatScreen
// Tipo         : StatelessWidget
// Descripción  : Envuelve ChatShellScreen en un Scaffold con el fondo del tema
//                y el color de acento propio del rol docente (cyan 0xFF0891B2).
// Uso          : Montado en la ruta '/t/chat' del ShellRoute del docente.
// -----------------------------------------------------------------------------
class TChatScreen extends StatelessWidget {
  const TChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ChatShellScreen(
        title: 'Chat',
        accentColor: Color(0xFF0891B2),
      ),
    );
  }
}

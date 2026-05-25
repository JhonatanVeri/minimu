// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_chat_screen.dart
// Descripción  : Pantalla de chat para el rol rector/admin/director. Delega
//                toda la lógica en ChatShellScreen con acento verde.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : chat_screen, app_theme
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../shared/widgets/chat_screen.dart';
import '../../../../core/theme/app_theme.dart';

class RChatScreen extends StatelessWidget {
  const RChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ChatShellScreen(
        title: 'Chat institucional',
        accentColor: AppColors.mediumGreen,
      ),
    );
  }
}

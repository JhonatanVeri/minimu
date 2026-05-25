// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_chat_screen.dart
// Descripción  : Pantalla de mensajería institucional para el rol padre.
//                Delega toda la lógica y UI al widget compartido ChatShellScreen
//                con acento rosa institucional.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : chat_screen (shared), app_theme
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../shared/widgets/chat_screen.dart';
import '../../../../core/theme/app_theme.dart';

class PChatScreen extends StatelessWidget {
  const PChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ChatShellScreen(
        title: 'Chat',
        accentColor: Color(0xFFEC4899),
      ),
    );
  }
}

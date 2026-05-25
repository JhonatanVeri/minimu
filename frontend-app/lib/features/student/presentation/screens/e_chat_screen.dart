// =============================================================================
// Archivo      : lib/features/student/presentation/screens/e_chat_screen.dart
// Descripción  : Pantalla de mensajería institucional para el estudiante.
//                Delega toda la lógica al widget compartido ChatShellScreen
//                con acento dorado institucional.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : chat_screen (shared), app_theme
// =============================================================================

import 'package:flutter/material.dart';
import '../../../../shared/widgets/chat_screen.dart';
import '../../../../core/theme/app_theme.dart';

class EChatScreen extends StatelessWidget {
  const EChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ChatShellScreen(
        title: 'Chat',
        accentColor: AppColors.gold,
      ),
    );
  }
}

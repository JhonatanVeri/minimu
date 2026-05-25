// =============================================================================
// Archivo      : lib/features/student/presentation/student_shell.dart
// Descripción  : Shell de navegación para el rol estudiante. Envuelve
//                MiniumShell con los 7 ítems del módulo estudiante.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter, minimu_shell
// =============================================================================

import 'package:flutter/material.dart';
import '../../../shared/widgets/minimu_shell.dart';

// -----------------------------------------------------------------------------
// Clase        : StudentShell
// Tipo         : StatelessWidget (shell de rol)
// Descripción  : Configura MiniumShell para el rol estudiante con 7 ítems:
//                Inicio, Notas, Actividades, Foro, Calendario, Chat y Perfil.
// Atributos    : child — pantalla activa renderizada dentro del shell
// -----------------------------------------------------------------------------
class StudentShell extends StatelessWidget {
  final Widget child;
  const StudentShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MiniumShell(
    title: 'MINIMU — Estudiante',
    items: const [
      NavItem('Inicio',       Icons.home_outlined,            '/e/dashboard'),
      NavItem('Mis notas',    Icons.grade_outlined,           '/e/notas'),
      NavItem('Actividades',  Icons.assignment_outlined,      '/e/actividades'),
      NavItem('Foro',         Icons.forum_outlined,           '/e/foro'),
      NavItem('Calendario',   Icons.calendar_month_outlined,  '/e/calendario'),
      NavItem('Chat',         Icons.chat_bubble_outline,      '/e/chat'),
      NavItem('Perfil',       Icons.person_outline,           '/e/configuracion'),
    ],
    child: child,
  );
}

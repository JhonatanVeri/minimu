// =============================================================================
// Archivo      : lib/features/teacher/presentation/teacher_shell.dart
// Descripción  : Shell de navegación para el rol docente. Envuelve MiniumShell
//                con los 8 ítems de navegación del módulo docente.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter, minimu_shell
// =============================================================================

import 'package:flutter/material.dart';
import '../../../shared/widgets/minimu_shell.dart';

// -----------------------------------------------------------------------------
// Clase        : TeacherShell
// Tipo         : StatelessWidget (shell de rol)
// Descripción  : Configura MiniumShell para el rol docente con 8 ítems:
//                Inicio, Cursos, Actividades, Calificaciones, Foro,
//                Calendario, Chat y Perfil.
// Atributos    : child — pantalla activa renderizada dentro del shell
// -----------------------------------------------------------------------------
class TeacherShell extends StatelessWidget {
  final Widget child;
  const TeacherShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MiniumShell(
    title: 'MINIMU — Docente',
    items: const [
      NavItem('Inicio',          Icons.dashboard_outlined,      '/t/dashboard'),
      NavItem('Cursos',          Icons.book_outlined,           '/t/cursos'),
      NavItem('Actividades',     Icons.assignment_outlined,     '/t/actividades'),
      NavItem('Calificaciones',  Icons.grade_outlined,          '/t/calificaciones'),
      NavItem('Foro',            Icons.forum_outlined,           '/t/foro'),
      NavItem('Calendario',      Icons.calendar_month_outlined, '/t/calendario'),
      NavItem('Chat',            Icons.chat_bubble_outline,     '/t/chat'),
      NavItem('Perfil',          Icons.person_outline,          '/t/configuracion'),
    ],
    child: child,
  );
}

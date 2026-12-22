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

/// Ítems de navegación de este rol (ids de traducción en navLabel).
const List<NavItem> teacherNavItems = [
      NavItem('home',          Icons.dashboard_outlined,      '/t/dashboard'),
      NavItem('courses',          Icons.book_outlined,           '/t/cursos'),
      NavItem('activities',     Icons.assignment_outlined,     '/t/actividades'),
      NavItem('gradebook',  Icons.grade_outlined,          '/t/calificaciones'),
      NavItem('forum',            Icons.forum_outlined,           '/t/foro'),
      NavItem('calendar',      Icons.calendar_month_outlined, '/t/calendario'),
      NavItem('chat',            Icons.chat_bubble_outline,     '/t/chat'),
      NavItem('profile',          Icons.person_outline,          '/t/configuracion'),
    ];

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
    items: teacherNavItems,
    child: child,
  );
}

// =============================================================================
// Archivo      : lib/features/rector/presentation/rector_shell.dart
// Descripción  : Shell de navegación para los roles rector, admin y director.
//                Envuelve MiniumShell con los 10 ítems del módulo rector.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter, minimu_shell
// =============================================================================

import 'package:flutter/material.dart';
import '../../../shared/widgets/minimu_shell.dart';

/// Ítems de navegación de este rol (ids de traducción en navLabel).
const List<NavItem> rectorNavItems = [
      NavItem('dashboard',    Icons.dashboard_outlined,        '/r/dashboard'),
      NavItem('staff',     Icons.people_outlined,           '/r/staff'),
      NavItem('courses',       Icons.book_outlined,             '/r/cursos'),
      NavItem('academic',    Icons.school_outlined,           '/r/academico'),
      NavItem('students',  Icons.person_outlined,           '/r/estudiantes'),
      NavItem('grades',        Icons.grade_outlined,            '/r/notas'),
      NavItem('analytics',    Icons.bar_chart_outlined,        '/r/analytics'),
      NavItem('calendar',   Icons.calendar_month_outlined,   '/r/calendario'),
      NavItem('chat',         Icons.chat_bubble_outline,       '/r/chat'),
      NavItem('settings',       Icons.settings_outlined,         '/r/configuracion'),
    ];

// -----------------------------------------------------------------------------
// Clase        : RectorShell
// Tipo         : StatelessWidget (shell de rol)
// Descripción  : Configura MiniumShell para rector/admin/director con 10 ítems:
//                Inicio, Staff, Académico, Cursos, Estudiantes, Notas,
//                Analytics, Calendario, Chat y Perfil.
// Atributos    : child — pantalla activa renderizada dentro del shell
// -----------------------------------------------------------------------------
class RectorShell extends StatelessWidget {
  final Widget child;
  const RectorShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MiniumShell(
    title: 'MINIMU',
    items: rectorNavItems,
    child: child,
  );
}

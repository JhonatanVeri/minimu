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
    items: const [
      NavItem('Dashboard',    Icons.dashboard_outlined,        '/r/dashboard'),
      NavItem('Personal',     Icons.people_outlined,           '/r/staff'),
      NavItem('Cursos',       Icons.book_outlined,             '/r/cursos'),
      NavItem('Académico',    Icons.school_outlined,           '/r/academico'),
      NavItem('Estudiantes',  Icons.person_outlined,           '/r/estudiantes'),
      NavItem('Notas',        Icons.grade_outlined,            '/r/notas'),
      NavItem('Analítica',    Icons.bar_chart_outlined,        '/r/analytics'),
      NavItem('Calendario',   Icons.calendar_month_outlined,   '/r/calendario'),
      NavItem('Chat',         Icons.chat_bubble_outline,       '/r/chat'),
      NavItem('Config',       Icons.settings_outlined,         '/r/configuracion'),
    ],
    child: child,
  );
}

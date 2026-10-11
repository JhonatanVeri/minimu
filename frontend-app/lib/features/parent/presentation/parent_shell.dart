// =============================================================================
// Archivo      : lib/features/parent/presentation/parent_shell.dart
// Descripción  : Shell de navegación para el rol padre/acudiente. Envuelve
//                MiniumShell con los 5 ítems de navegación del módulo padre.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter, minimu_shell
// =============================================================================

import 'package:flutter/material.dart';
import '../../../shared/widgets/minimu_shell.dart';

/// Ítems de navegación de este rol (ids de traducción en navLabel).
const List<NavItem> parentNavItems = [
      NavItem('home',      Icons.home_outlined,            '/p/dashboard'),
      NavItem('grades',       Icons.grade_outlined,           '/p/notas'),
      NavItem('calendar',  Icons.calendar_month_outlined,  '/p/calendario'),
      NavItem('chat',        Icons.chat_bubble_outline,      '/p/chat'),
      NavItem('profile',      Icons.person_outline,           '/p/configuracion'),
    ];

// -----------------------------------------------------------------------------
// Clase        : ParentShell
// Tipo         : StatelessWidget (shell de rol)
// Descripción  : Configura MiniumShell para el rol padre con 5 ítems:
//                Inicio, Notas, Calendario, Chat y Perfil.
// Atributos    : child — pantalla activa renderizada dentro del shell
// -----------------------------------------------------------------------------
class ParentShell extends StatelessWidget {
  final Widget child;
  const ParentShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MiniumShell(
    title: 'MINIMU — Acudiente',
    items: parentNavItems,
    child: child,
  );
}

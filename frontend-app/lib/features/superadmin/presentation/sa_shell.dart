// =============================================================================
// Archivo      : lib/features/superadmin/presentation/sa_shell.dart
// Descripción  : Shell de navegación para el rol superadmin. Envuelve
//                MiniumShell con los 6 ítems del módulo superadmin.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter, minimu_shell
// =============================================================================

import 'package:flutter/material.dart';
import '../../../shared/widgets/minimu_shell.dart';

// -----------------------------------------------------------------------------
// Clase        : SaShell
// Tipo         : StatelessWidget (shell de rol)
// Descripción  : Configura MiniumShell para el rol superadmin con 6 ítems:
//                Inicio, Instituciones, Solicitudes, Usuarios, Soporte y Config.
// Atributos    : child — pantalla activa renderizada dentro del shell
// -----------------------------------------------------------------------------
class SaShell extends StatelessWidget {
  final Widget child;
  const SaShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MiniumShell(
    title: 'MINIMU — Superadmin',
    items: const [
      NavItem('Dashboard',    Icons.dashboard_outlined,       '/sa/dashboard'),
      NavItem('Instituciones',Icons.business_outlined,        '/sa/instituciones'),
      NavItem('Solicitudes',  Icons.inbox_outlined,           '/sa/solicitudes'),
      NavItem('Usuarios',     Icons.people_outlined,          '/sa/usuarios'),
      NavItem('Soporte',      Icons.support_agent_outlined,   '/sa/soporte'),
      NavItem('Config',       Icons.settings_outlined,        '/sa/config'),
    ],
    child: child,
  );
}

// =============================================================================
// Archivo      : lib/features/superadmin/presentation/screens/sa_config_screen.dart
// Descripción  : Pantalla de perfil y configuración del superadmin. Muestra
//                datos del usuario con acento púrpura y utiliza los widgets
//                de perfil compartidos para uniformidad visual.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, profile_widgets
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_cubit.dart';
import '../../../../shared/widgets/profile_widgets.dart';

class SaConfigScreen extends StatelessWidget {
  const SaConfigScreen({super.key});

  static const _saAccent = Color(0xFF7C3AED);

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Configuración',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
          ),
          const Text(
            'Perfil y ajustes del sistema',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 24),

          ProfileHeader(
            name: user?.name,
            roleLabel: 'SUPERADMIN',
            accentColor: _saAccent,
            fallbackInitial: 'S',
          ),
          const SizedBox(height: 28),

          ProfileSectionCard(title: 'Datos personales', children: [
            ProfileInfoTile(
                label: 'Nombre completo',
                value: user?.name ?? '—',
                icon: Icons.person_outline),
            ProfileInfoTile(
                label: 'Correo electrónico',
                value: user?.email ?? '—',
                icon: Icons.email_outlined),
          ]),
          const SizedBox(height: 14),

          ProfileSectionCard(
            title: 'Sistema',
            icon: Icons.settings_outlined,
            children: [
              ProfileInfoTile(
                label: 'Versión',
                value: 'MINIMU v1.0.0',
                icon: Icons.info_outline,
              ),
              ProfileInfoTile(
                label: 'Plataforma',
                value: Theme.of(context).platform.name.toUpperCase(),
                icon: Icons.devices_outlined,
              ),
            ],
          ),
          const SizedBox(height: 14),

          ProfileSectionCard(
            title: 'Seguridad',
            icon: Icons.shield_outlined,
            children: [
              ProfileInfoTile(
                label: 'Autenticación 2FA',
                value: 'Habilitada para todos los usuarios',
                icon: Icons.lock_outlined,
              ),
              ProfileInfoTile(
                label: 'Sesión activa',
                value: user != null ? 'Autenticado' : 'Sin sesión',
                icon: Icons.verified_user_outlined,
                valueColor:
                    user != null ? AppColors.mediumGreen : Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 14),

          const ProfileChangePasswordCard(),
          const SizedBox(height: 28),
          const ProfileLogoutButton(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

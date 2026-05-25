// =============================================================================
// Archivo      : lib/features/rector/presentation/screens/r_configuracion_screen.dart
// Descripción  : Pantalla de perfil y configuración para el rol rector.
//                Muestra datos del usuario, institución y escala de
//                calificaciones usando los widgets de perfil compartidos.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, app_theme, auth_cubit, profile_widgets,
//                support_chat_screen
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../../../shared/widgets/profile_widgets.dart';
import '../../../support/presentation/support_chat_screen.dart';

class RConfiguracionScreen extends StatelessWidget {
  const RConfiguracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;

    final roleLabel = switch (user?.role.name) {
      'rector'   => 'RECTOR',
      'admin'    => 'ADMINISTRADOR',
      'director' => 'DIRECTOR',
      _          => 'DIRECTIVO',
    };

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      floatingActionButton: const SupportFab(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Mi perfil',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold, color: AppColors.darkGreen)),
          const Text('Información de tu cuenta',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          const SizedBox(height: 24),

          ProfileHeader(
            name: user?.name,
            roleLabel: roleLabel,
            accentColor: AppColors.darkGreen,
            fallbackInitial: 'R',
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

          if (inst != null) ...[
            ProfileSectionCard(title: 'Mi institución', children: [
              ProfileInfoTile(
                  label: 'Nombre',
                  value: inst.name,
                  icon: Icons.business_outlined),
              if (inst.nit != null)
                ProfileInfoTile(
                    label: 'NIT',
                    value: inst.nit!,
                    icon: Icons.badge_outlined),
              ProfileInfoTile(
                  label: 'Estado',
                  value: inst.status,
                  icon: Icons.check_circle_outline),
              ProfileInfoTile(
                  label: 'Modalidad de período',
                  value: inst.periodMode,
                  icon: Icons.calendar_view_month_outlined),
            ]),
            const SizedBox(height: 14),
          ],

          ProfileSectionCard(title: 'Escala de calificaciones', children: [
            ProfileInfoTile(
                label: 'Nota mínima aprobatoria',
                value: inst != null ? '${inst.gradingMin}' : '3.0',
                icon: Icons.grade_outlined),
            ProfileInfoTile(
                label: 'Nota máxima',
                value: inst != null ? '${inst.gradingMax}' : '5.0',
                icon: Icons.star_outline),
          ]),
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

// =============================================================================
// Archivo      : lib/features/parent/presentation/screens/p_configuracion_screen.dart
// Descripción  : Pantalla de perfil y configuración para el rol padre/acudiente.
//                Muestra datos personales e institucionales usando los widgets
//                de perfil compartidos. Incluye FAB de soporte.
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

class PConfiguracionScreen extends StatelessWidget {
  const PConfiguracionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final inst = authState is AuthAuthenticated ? authState.institution : null;

    const accent = Color(0xFFEC4899);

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
            roleLabel: 'ACUDIENTE',
            accentColor: accent,
            fallbackInitial: 'P',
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
            ProfileSectionCard(title: 'Institución de mis hijos', children: [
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
                  label: 'Período',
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

// =============================================================================
// Archivo      : lib/shared/widgets/profile_widgets.dart
// Descripción  : Widgets de perfil de usuario compartidos entre todos los roles:
//                ProfileHeader (avatar + nombre + rol), ProfileSectionCard
//                (sección con título e ícono), ProfileInfoTile (fila clave/valor)
//                y AvatarUploadWidget (selector y subida de foto de perfil).
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:convert, flutter_bloc, image_picker, app_theme,
//                auth_cubit
// =============================================================================

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/domain/auth_cubit.dart';

// ── ProfileSectionCard ────────────────────────────────────────────────────────

class ProfileSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final IconData? icon;

  const ProfileSectionCard({
    super.key,
    required this.title,
    required this.children,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EDE5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: icon != null
                  ? Row(children: [
                      Icon(icon, size: 16, color: AppColors.mediumGreen),
                      const SizedBox(width: 8),
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: AppColors.darkGreen)),
                    ])
                  : Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.darkGreen)),
            ),
            const Divider(height: 1, color: Color(0xFFE5EDE5)),
            ...children,
          ],
        ),
      );
}

// ── ProfileInfoTile ───────────────────────────────────────────────────────────

class ProfileInfoTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const ProfileInfoTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        leading: Icon(icon, size: 18, color: AppColors.textMuted),
        title: Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        subtitle: Text(value,
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.darkGreen)),
      );
}

// ── ProfileChangePasswordCard ─────────────────────────────────────────────────

class ProfileChangePasswordCard extends StatefulWidget {
  const ProfileChangePasswordCard({super.key});

  @override
  State<ProfileChangePasswordCard> createState() =>
      _ProfileChangePasswordCardState();
}

class _ProfileChangePasswordCardState
    extends State<ProfileChangePasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  bool _loading = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context
          .read<AuthCubit>()
          .changePassword(_currentCtrl.text.trim(), _newCtrl.text.trim());
      if (!mounted) return;
      _currentCtrl.clear();
      _newCtrl.clear();
      _confirmCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contraseña actualizada correctamente'),
          backgroundColor: Color(0xFF166534),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => ProfileSectionCard(
        title: 'Cambiar contraseña',
        icon: Icons.lock_outline,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _PasswordField(
                    controller: _currentCtrl,
                    label: 'Contraseña actual',
                    show: _showCurrent,
                    onToggle: () =>
                        setState(() => _showCurrent = !_showCurrent),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 10),
                  _PasswordField(
                    controller: _newCtrl,
                    label: 'Nueva contraseña',
                    show: _showNew,
                    onToggle: () => setState(() => _showNew = !_showNew),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requerido';
                      if (v.length < 8) return 'Mínimo 8 caracteres';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  _PasswordField(
                    controller: _confirmCtrl,
                    label: 'Confirmar nueva contraseña',
                    show: _showConfirm,
                    onToggle: () =>
                        setState(() => _showConfirm = !_showConfirm),
                    validator: (v) => v != _newCtrl.text
                        ? 'Las contraseñas no coinciden'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.darkGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : const Text('Actualizar contraseña',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool show;
  final VoidCallback onToggle;
  final String? Function(String?) validator;

  const _PasswordField({
    required this.controller,
    required this.label,
    required this.show,
    required this.onToggle,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        obscureText: !show,
        validator: validator,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          labelText: label,
          labelStyle:
              const TextStyle(fontSize: 12, color: AppColors.textMuted),
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5EDE5)),
          ),
          suffixIcon: IconButton(
            icon: Icon(show ? Icons.visibility_off : Icons.visibility,
                size: 18, color: AppColors.textMuted),
            onPressed: onToggle,
          ),
        ),
      );
}

// ── ProfileLogoutButton ───────────────────────────────────────────────────────

class ProfileLogoutButton extends StatelessWidget {
  const ProfileLogoutButton({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          icon: const Icon(Icons.logout, size: 18, color: Color(0xFFDC2626)),
          label: const Text('Cerrar sesión',
              style: TextStyle(
                  color: Color(0xFFDC2626), fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Color(0xFFDC2626)),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => context.read<AuthCubit>().logout(),
        ),
      );
}

// ── ProfileHeader (with editable avatar) ─────────────────────────────────────

class ProfileHeader extends StatefulWidget {
  final String? name;
  final String roleLabel;
  final Color accentColor;
  final String fallbackInitial;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.roleLabel,
    required this.accentColor,
    required this.fallbackInitial,
  });

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  bool _uploading = false;

  Future<void> _pickAvatar() async {
    final cubit = context.read<AuthCubit>();
    final picker = ImagePicker();

    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Icon(Icons.photo_library_outlined,
                  color: widget.accentColor),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: Icon(Icons.camera_alt_outlined,
                  color: widget.accentColor),
              title: const Text('Tomar una foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (source == null) return;

    final xFile = await picker.pickImage(
      source: source,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 72,
    );
    if (xFile == null || !mounted) return;

    final bytes = await xFile.readAsBytes();
    final base64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';

    setState(() => _uploading = true);
    try {
      await cubit.updateAvatar(base64);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo subir la foto. Intenta de nuevo.')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final avatarUrl = authState is AuthAuthenticated ? authState.user.avatarUrl : null;
    final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;

    return Center(
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: _uploading ? null : _pickAvatar,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.accentColor.withValues(alpha: 0.12),
                    border: Border.all(
                        color: widget.accentColor.withValues(alpha: 0.30),
                        width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: widget.accentColor.withAlpha(30),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: _uploading
                        ? Center(
                            child: CircularProgressIndicator(
                                color: widget.accentColor, strokeWidth: 2))
                        : hasAvatar
                            ? _AvatarImage(avatarUrl: avatarUrl)
                            : _Initials(
                                name: widget.name,
                                fallback: widget.fallbackInitial,
                                accentColor: widget.accentColor,
                              ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 2,
                child: GestureDetector(
                  onTap: _uploading ? null : _pickAvatar,
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: widget.accentColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: widget.accentColor.withAlpha(60),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.camera_alt,
                        color: Colors.white, size: 15),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(widget.name ?? '—',
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkGreen)),
          const SizedBox(height: 6),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: widget.accentColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(widget.roleLabel,
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: widget.accentColor,
                    letterSpacing: 1.2)),
          ),
        ],
      ),
    );
  }
}

// ── Internal helpers ──────────────────────────────────────────────────────────

class _AvatarImage extends StatelessWidget {
  final String avatarUrl;
  const _AvatarImage({required this.avatarUrl});

  @override
  Widget build(BuildContext context) {
    try {
      final data = avatarUrl.contains(',')
          ? avatarUrl.split(',')[1]
          : avatarUrl;
      return Image.memory(
        base64Decode(data),
        fit: BoxFit.cover,
        width: 96,
        height: 96,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }
}

class _Initials extends StatelessWidget {
  final String? name;
  final String fallback;
  final Color accentColor;
  const _Initials(
      {required this.name,
      required this.fallback,
      required this.accentColor});

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          name?.isNotEmpty == true ? name![0].toUpperCase() : fallback,
          style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: accentColor),
        ),
      );
}

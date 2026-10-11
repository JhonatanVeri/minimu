// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/login_screen.dart
// Descripción  : Inicio de sesión (email/contraseña → OTP → JWT) con estilo
//                Glass Design Pro. Errores localizados por código del backend,
//                intentos restantes y aviso del bloqueo temporal (5 intentos →
//                15 min). La lógica de autenticación no cambió.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/glass/glass.dart';
import '../../../support/presentation/support_chat_screen.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_cubit.dart';
import '../../domain/auth_error.dart';
import '../../domain/auth_validators.dart';
import '../widgets/auth_kit.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _lock = CountdownController();
  bool _touchedEmail = false;
  bool _touchedPass = false;
  bool _loading = false;
  AuthErrorView? _error;

  @override
  void initState() {
    super.initState();
    _lock.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _lock.dispose();
    super.dispose();
  }

  String? _emailError(AppLocalizations l10n) {
    final v = _emailCtrl.text;
    if (v.trim().isEmpty) return l10n.authErrorsEmailRequired;
    if (!isValidEmail(v)) return l10n.authErrorsEmailInvalid;
    return null;
  }

  String? _passError(AppLocalizations l10n) =>
      _passCtrl.text.isEmpty ? l10n.authErrorsPasswordRequired : null;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _touchedEmail = true;
      _touchedPass = true;
    });
    if (_emailError(l10n) != null || _passError(l10n) != null) return;

    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await context.read<AuthCubit>().login(email, pass);
      if (!mounted) return;
      if (result is TwoFactorRequired) {
        context.push('/otp', extra: {
          'userId': result.userId,
          'emailHint': result.emailHint,
          'email': email,
          'password': pass,
          'retryAfter': result.retryAfter,
        });
      }
    } catch (e) {
      if (!mounted) return;
      final view = authErrorView(l10n, e);
      if (view.locked) _lock.start(view.retryAfter ?? 0);
      setState(() => _error = view);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final err = _error;
    final lockTime = _lock.remaining > 0 ? formatMmSs(_lock.remaining) : null;
    final blocked = err?.locked == true && _lock.remaining > 0;

    return AuthShell(
      image: 'assets/escritorio.png',
      caption: l10n.authLoginCaption,
      floatingActionButton: const SupportFab(),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthLogo(tagline: l10n.authTagline),
            const SizedBox(height: AppSpacing.xl),
            AuthHeading(
                title: l10n.authLoginHeading, subtitle: l10n.authLoginSubheading),
            const SizedBox(height: AppSpacing.xl),
            GlassTextField(
              controller: _emailCtrl,
              label: l10n.authFieldsEmail,
              hint: l10n.authFieldsEmailPlaceholder,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              errorText: _touchedEmail ? _emailError(l10n) : null,
              onChanged: (_) => setState(() => _touchedEmail = true),
            ),
            const SizedBox(height: AppSpacing.lg),
            GlassTextField(
              controller: _passCtrl,
              label: l10n.authFieldsPassword,
              hint: l10n.authFieldsPasswordPlaceholder,
              icon: Icons.lock_outline,
              obscure: true,
              toggleObscureLabel: l10n.authFieldsShowPassword,
              textInputAction: TextInputAction.done,
              errorText: _touchedPass ? _passError(l10n) : null,
              onChanged: (_) => setState(() => _touchedPass = true),
              onSubmitted: (_) => _submit(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/reset-password'),
                style: TextButton.styleFrom(
                  foregroundColor: g.primary,
                  minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
                ),
                child: Text(l10n.authLoginForgot,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            if (err != null) ...[
              if (err.locked)
                LockoutBanner(
                  title: l10n.authErrorsLockedTitle,
                  message: lockTime != null
                      ? l10n.authErrorsLockedUntil(lockTime)
                      : err.message,
                )
              else
                FormErrorBanner(err.message),
              const SizedBox(height: AppSpacing.lg),
            ],
            GlassButton(
              label: _loading ? l10n.authLoginSubmitting : l10n.authLoginSubmit,
              loading: _loading,
              onPressed: blocked ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                for (final (icon, label) in [
                  (Icons.groups_outlined, l10n.authLoginFeatureMulti),
                  (Icons.grid_view_outlined, l10n.authLoginFeatureAcademic),
                  (Icons.verified_user_outlined, l10n.authLoginFeatureSecure),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: GlassSurface(
                        variant: GlassVariant.subtle,
                        blur: false,
                        radius: AppRadius.md,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 4, vertical: AppSpacing.md),
                        child: Column(
                          children: [
                            Icon(icon, size: 18, color: g.primary),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: g.mutedForeground,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

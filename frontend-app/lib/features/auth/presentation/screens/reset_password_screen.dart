// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/reset_password_screen.dart
// Descripción  : Recuperación de contraseña en tres estados: solicitar enlace,
//                confirmación de envío y nueva contraseña (con token de URL).
//                Validación en línea, medidor de seguridad y reglas. Estilo Glass.
// Uso          : GoRoute(path: '/reset-password', builder: (_, state) =>
//                  ResetPasswordScreen(token: state.uri.queryParameters['token']))
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/glass/glass.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_error.dart';
import '../../domain/auth_validators.dart';
import '../widgets/auth_kit.dart';

enum _ResetStep { request, sent, newPassword, success }

class ResetPasswordScreen extends StatefulWidget {
  final String? token;
  const ResetPasswordScreen({super.key, this.token});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _repo = AuthRepository();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  late _ResetStep _step =
      widget.token != null ? _ResetStep.newPassword : _ResetStep.request;
  bool _loading = false;
  bool _touchedEmail = false;
  bool _touchedPass = false;
  bool _touchedConfirm = false;
  AuthErrorView? _error;
  Timer? _redirect;

  @override
  void dispose() {
    _redirect?.cancel();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  String? _emailError(AppLocalizations l10n) {
    final v = _emailCtrl.text;
    if (v.trim().isEmpty) return l10n.authErrorsEmailRequired;
    if (!isValidEmail(v)) return l10n.authErrorsEmailInvalid;
    return null;
  }

  String? _passError(AppLocalizations l10n) =>
      passwordChecks(_passCtrl.text).min ? null : l10n.authErrorsPasswordMin;

  String? _confirmError(AppLocalizations l10n) =>
      (_confirmCtrl.text.isNotEmpty && _confirmCtrl.text == _passCtrl.text)
          ? null
          : l10n.authErrorsPasswordsMismatch;

  Future<void> _requestReset() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _touchedEmail = true);
    if (_emailError(l10n) != null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _repo.requestPasswordReset(_emailCtrl.text.trim());
      if (mounted) setState(() => _step = _ResetStep.sent);
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            authErrorView(l10n, e, context: AuthErrorContext.resetRequest));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmReset() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _touchedPass = true;
      _touchedConfirm = true;
    });
    if (_passError(l10n) != null || _confirmError(l10n) != null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _repo.confirmPasswordReset(widget.token ?? '', _passCtrl.text);
      if (!mounted) return;
      setState(() => _step = _ResetStep.success);
      _redirect = Timer(const Duration(seconds: 3), () {
        if (mounted) context.go('/login');
      });
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            authErrorView(l10n, e, context: AuthErrorContext.resetConfirm));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _status(IconData icon, Color color, String title, String body,
      List<Widget> actions) {
    final g = GlassTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(icon, size: 34, color: color),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(title,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: g.foreground)),
        const SizedBox(height: AppSpacing.sm),
        Text(body,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: g.mutedForeground, height: 1.4)),
        const SizedBox(height: AppSpacing.xl),
        ...actions,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final err = _error;

    final backLink = TextButton(
      onPressed: () => context.go('/login'),
      style: TextButton.styleFrom(
        foregroundColor: g.mutedForeground,
        minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
      ),
      child: Text('← ${l10n.authBackToLogin}'),
    );

    final Widget content = switch (_step) {
      _ResetStep.success => _status(
          Icons.check_circle_outline,
          g.success,
          l10n.authResetSuccessHeading,
          l10n.authResetSuccessBody,
          [
            GlassButton(
                label: l10n.authResetGoLogin,
                onPressed: () => context.go('/login')),
          ],
        ),
      _ResetStep.sent => _status(
          Icons.mark_email_read_outlined,
          g.primary,
          l10n.authResetSentHeading,
          l10n.authResetSentBody,
          [
            GlassButton(
              variant: GlassButtonVariant.glass,
              label: '← ${l10n.authBackToLogin}',
              onPressed: () => context.go('/login'),
            ),
          ],
        ),
      _ResetStep.request => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(
                title: l10n.authResetRequestHeading,
                subtitle: l10n.authResetRequestIntro),
            const SizedBox(height: AppSpacing.xl),
            GlassTextField(
              controller: _emailCtrl,
              label: l10n.authFieldsEmail,
              hint: l10n.authFieldsEmailPlaceholder,
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              errorText: _touchedEmail ? _emailError(l10n) : null,
              onChanged: (_) => setState(() => _touchedEmail = true),
              onSubmitted: (_) => _requestReset(),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (err != null) ...[
              FormErrorBanner(err.message),
              const SizedBox(height: AppSpacing.lg),
            ],
            GlassButton(
              label: _loading ? l10n.authResetSending : l10n.authResetSend,
              loading: _loading,
              onPressed: _requestReset,
            ),
            const SizedBox(height: AppSpacing.sm),
            backLink,
          ],
        ),
      _ResetStep.newPassword => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeading(
                title: l10n.authResetNewHeading, subtitle: l10n.authResetNewIntro),
            const SizedBox(height: AppSpacing.xl),
            GlassTextField(
              controller: _passCtrl,
              label: l10n.authResetNewPassword,
              icon: Icons.lock_outline,
              obscure: true,
              toggleObscureLabel: l10n.authFieldsShowPassword,
              textInputAction: TextInputAction.next,
              errorText: _touchedPass ? _passError(l10n) : null,
              onChanged: (_) => setState(() => _touchedPass = true),
            ),
            const SizedBox(height: AppSpacing.lg),
            GlassTextField(
              controller: _confirmCtrl,
              label: l10n.authResetConfirmPassword,
              icon: Icons.lock_outline,
              obscure: true,
              toggleObscureLabel: l10n.authFieldsShowPassword,
              textInputAction: TextInputAction.done,
              errorText: _touchedConfirm ? _confirmError(l10n) : null,
              onChanged: (_) => setState(() => _touchedConfirm = true),
              onSubmitted: (_) => _confirmReset(),
            ),
            const SizedBox(height: AppSpacing.lg),
            Builder(builder: (_) {
              final strength = passwordStrength(_passCtrl.text);
              final checks = passwordChecks(_passCtrl.text);
              final strengthText = [
                l10n.authResetStrength0,
                l10n.authResetStrength1,
                l10n.authResetStrength2,
                l10n.authResetStrength3,
                l10n.authResetStrength4,
              ][strength];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StrengthMeter(
                      score: strength,
                      label: l10n.authResetStrength,
                      text: strengthText),
                  const SizedBox(height: AppSpacing.md),
                  RuleList(rules: [
                    (checks.min, l10n.authResetRuleMin),
                    (checks.mix, l10n.authResetRuleMix),
                    (
                      _confirmCtrl.text.isNotEmpty &&
                          _confirmCtrl.text == _passCtrl.text,
                      l10n.authResetRuleMatch
                    ),
                  ]),
                ],
              );
            }),
            const SizedBox(height: AppSpacing.lg),
            if (err != null) ...[
              FormErrorBanner(err.message),
              const SizedBox(height: AppSpacing.lg),
            ],
            GlassButton(
              label: _loading ? l10n.authResetChanging : l10n.authResetChange,
              loading: _loading,
              onPressed: _confirmReset,
            ),
            const SizedBox(height: AppSpacing.sm),
            backLink,
          ],
        ),
    };

    return AuthShell(
      image: 'assets/contraseña.png',
      caption: l10n.authResetCaption,
      imageRight: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthLogo(tagline: l10n.authTagline),
          const SizedBox(height: AppSpacing.xl),
          content,
        ],
      ),
    );
  }
}

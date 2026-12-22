// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/otp_screen.dart
// Descripción  : Verificación en dos pasos con casillas OTP (autoverificación al
//                completar, pegado, autocompletado del sistema), contador de
//                expiración y reenvío con cuenta regresiva. Estilo Glass.
// Uso          : context.push('/otp', extra: {'userId': ..., 'emailHint': ...,
//                'email': ..., 'password': ..., 'retryAfter': 540})
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/glass/glass.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_cubit.dart';
import '../../domain/auth_error.dart';
import '../../domain/auth_validators.dart';
import '../widgets/auth_kit.dart';

class OtpScreen extends StatefulWidget {
  final String userId;
  final String emailHint;
  final String email;
  final String password;
  final int retryAfter;

  const OtpScreen({
    super.key,
    required this.userId,
    required this.emailHint,
    required this.email,
    required this.password,
    this.retryAfter = 600,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _countdown = CountdownController();
  String _code = '';
  int _attempt = 0; // cambia tras un error para remontar las casillas
  bool _loading = false;
  AuthErrorView? _error;
  late String _emailHint = widget.emailHint;

  @override
  void initState() {
    super.initState();
    _countdown.addListener(() => setState(() {}));
    _countdown.start(widget.retryAfter);
  }

  @override
  void dispose() {
    _countdown.dispose();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    if (_loading || code.length != 6) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await context.read<AuthCubit>().verify2fa(widget.userId, code);
      // Éxito: el router redirige automáticamente al dashboard del rol.
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = authErrorView(l10n, e, context: AuthErrorContext.otp);
        _code = '';
        _attempt++;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await AuthRepository().login(widget.email, widget.password);
      if (result is TwoFactorRequired && mounted) {
        _countdown.start(result.retryAfter);
        setState(() {
          _emailHint = result.emailHint;
          _code = '';
          _attempt++;
        });
        messenger.showSnackBar(SnackBar(content: Text(l10n.authOtpResent)));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error =
            authErrorView(l10n, e, context: AuthErrorContext.resend));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = GlassTheme.of(context);
    final left = _countdown.remaining;
    final err = _error;

    return AuthShell(
      image: 'assets/escritorio.png',
      caption: l10n.authLoginCaption,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthLogo(tagline: l10n.authTagline),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: g.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(Icons.mail_outline, size: 28, color: g.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AuthHeading(
            title: l10n.authOtpHeading,
            subtitle:
                '${l10n.authOtpHint} ${_emailHint.isEmpty ? l10n.authOtpYourEmail : _emailHint}',
          ),
          const SizedBox(height: AppSpacing.xl),
          OtpField(
            key: ValueKey(_attempt),
            value: _code,
            enabled: !_loading,
            invalid: err != null && !err.locked,
            semanticLabel: l10n.authOtpHeading,
            onChanged: (v) => setState(() => _code = v),
            onCompleted: _verify,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.authOtpPaste,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: g.mutedForeground)),
          const SizedBox(height: AppSpacing.lg),
          if (left > 0) ...[
            Text(
              '${left < 60 ? l10n.authOtpExpiring : l10n.authOtpRemaining} · ${formatMmSs(left)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: left < 60 ? g.danger : g.mutedForeground,
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: SizedBox(
                width: 160,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: (left / 600).clamp(0, 1).toDouble(),
                    minHeight: 6,
                    backgroundColor: g.mutedForeground.withValues(alpha: 0.2),
                    color: left < 60 ? g.danger : g.primary,
                  ),
                ),
              ),
            ),
          ] else
            Text(l10n.authOtpExpired,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: g.warning)),
          const SizedBox(height: AppSpacing.lg),
          if (err != null) ...[
            if (err.locked)
              LockoutBanner(title: l10n.authErrorsLockedTitle, message: err.message)
            else
              FormErrorBanner(err.message),
            const SizedBox(height: AppSpacing.lg),
          ],
          GlassButton(
            label: _loading ? l10n.authOtpVerifying : l10n.authOtpVerify,
            loading: _loading,
            onPressed: _code.length == 6 ? () => _verify(_code) : null,
          ),
          const SizedBox(height: AppSpacing.md),
          GlassButton(
            variant: GlassButtonVariant.glass,
            label: left > 0
                ? l10n.authOtpResendIn(formatMmSs(left))
                : l10n.authOtpResend,
            onPressed: (_loading || left > 0) ? null : _resend,
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () {
              context.read<AuthCubit>().cancelOtp();
              context.go('/login');
            },
            style: TextButton.styleFrom(
              foregroundColor: g.mutedForeground,
              minimumSize: const Size(kMinTouchTarget, kMinTouchTarget),
            ),
            child: Text('← ${l10n.authBackToLogin}'),
          ),
        ],
      ),
    );
  }
}

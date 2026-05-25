// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/otp_screen.dart
// Descripción  : Pantalla de verificación OTP (segundo factor de autenticación).
//                Muestra un campo de 6 dígitos, un temporizador circular de
//                cuenta regresiva y permite reenviar el código al email.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:async, flutter_bloc, go_router, auth_repository,
//                auth_cubit, auth_widgets
// =============================================================================

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_cubit.dart';
import '../widgets/auth_widgets.dart';

// -----------------------------------------------------------------------------
// Clase        : OtpScreen
// Tipo         : StatefulWidget (pantalla)
// Descripción  : Pantalla de verificación en dos pasos. Recibe el userId y
//                emailHint del paso anterior, gestiona el temporizador de
//                expiración (60 s) y llama a AuthCubit.verify2fa al enviar.
// Atributos    : userId    — ID del usuario pendiente de verificación
//                emailHint — email parcialmente enmascarado para mostrar
//                email     — email completo para reenvío
//                password  — contraseña para reintento tras expiración
// Uso          : context.push('/otp', extra: {'userId': ..., ...})
// -----------------------------------------------------------------------------
class OtpScreen extends StatefulWidget {
  final String userId;
  final String emailHint;
  final String email;
  final String password;

  const OtpScreen({
    super.key,
    required this.userId,
    required this.emailHint,
    required this.email,
    required this.password,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _codeCtrl = TextEditingController();
  bool _loading = false;
  String? _error;
  int _secondsLeft = 600;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_codeCtrl.text.length != 6) {
      setState(() => _error = 'Ingresa los 6 dígitos');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await context.read<AuthCubit>().verify2fa(widget.userId, _codeCtrl.text.trim());
      // Éxito: el router redirige automáticamente al dashboard
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = 'Error inesperado. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    setState(() { _loading = true; _error = null; });
    try {
      final result = await AuthRepository().login(widget.email, widget.password);
      if (result is TwoFactorRequired && mounted) {
        setState(() => _secondsLeft = result.retryAfter);
        _startTimer();
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo reenviar el código.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (_secondsLeft % 60).toString().padLeft(2, '0');
    final pct = _secondsLeft / 600;
    final timerColor = _secondsLeft < 60
        ? const Color(0xFFEF4444)
        : _secondsLeft < 180
            ? const Color(0xFFF59E0B)
            : const Color(0xFF2E5E1E);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const FloatingCirclesBg(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 32, vertical: 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/logo.png', height: 80),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'VERIFICACIÓN EN DOS PASOS',
                              style: TextStyle(
                                fontSize: 9,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: 24),

                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E5E1E).withAlpha(20),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.mark_email_unread_outlined,
                          color: Color(0xFF2E5E1E),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        'Código enviado a',
                        style: TextStyle(
                            color: Colors.grey.shade500, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        widget.emailHint,
                        style: const TextStyle(
                          color: Color(0xFF2E5E1E),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      CircularTimer(
                        pct: pct,
                        label: '$minutes:$secs',
                        color: timerColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _secondsLeft < 60
                            ? '¡Código por expirar!'
                            : 'Tiempo restante',
                        style: TextStyle(
                          fontSize: 11,
                          color: timerColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),

                      TextField(
                        controller: _codeCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 8,
                          color: Color(0xFF333333),
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: '······',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade300,
                              letterSpacing: 8,
                              fontSize: 30),
                          border: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                          enabledBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xFF2E5E1E), width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      if (_error != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            border:
                                Border.all(color: const Color(0xFFFECACA)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _error!,
                            style: const TextStyle(
                                color: Color(0xFFEF4444), fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      GreenGradientButton(
                        label: 'VERIFICAR',
                        loading: _loading,
                        onPressed: _verify,
                      ),
                      const SizedBox(height: 16),

                      TextButton(
                        onPressed:
                            (_secondsLeft > 0 || _loading) ? null : _resend,
                        child: Text(
                          _secondsLeft > 0
                              ? 'Reenviar código en $minutes:$secs'
                              : 'Reenviar código',
                          style: TextStyle(
                            fontSize: 12,
                            color: _secondsLeft > 0
                                ? Colors.grey.shade400
                                : const Color(0xFF2E5E1E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          context.read<AuthCubit>().cancelOtp();
                          if (context.mounted) context.go('/login');
                        },
                        child: Text(
                          'Volver al inicio de sesión',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade400),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

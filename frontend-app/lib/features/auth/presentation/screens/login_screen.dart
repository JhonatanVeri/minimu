// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/login_screen.dart
// Descripción  : Pantalla de inicio de sesión con layout adaptativo.
//                En pantallas anchas muestra un panel izquierdo ilustrativo
//                (_WideLayout) y en móvil una tarjeta compacta (_MobileLayout).
//                Gestiona el flujo de login simple y redirige a /otp si se
//                requiere verificación en dos pasos.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, go_router, auth_repository, auth_cubit,
//                auth_widgets, support_chat_screen
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_cubit.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/preferences_button.dart';
import '../widgets/auth_widgets.dart';
import '../../../support/presentation/support_chat_screen.dart';

// -----------------------------------------------------------------------------
// Clase        : LoginScreen
// Tipo         : StatefulWidget (pantalla)
// Descripción  : Pantalla principal de autenticación. Detecta el ancho de
//                pantalla para elegir entre layout ancho o móvil. El estado
//                interno maneja email, contraseña, visibilidad y errores.
// Atributos    : (sin props — widget raíz de ruta /login)
// Uso          : GoRoute(path: '/login', builder: (_, _) => const LoginScreen())
// -----------------------------------------------------------------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    if (email.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Completa todos los campos');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      final result = await context.read<AuthCubit>().login(email, pass);
      if (!mounted) return;
      if (result is TwoFactorRequired) {
        context.push('/otp', extra: {
          'userId': result.userId,
          'emailHint': result.emailHint,
          'email': email,
          'password': pass,
        });
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = _LoginForm(
      emailCtrl: _emailCtrl,
      passCtrl: _passCtrl,
      obscure: _obscure,
      loading: _loading,
      error: _error,
      onToggleObscure: () => setState(() => _obscure = !_obscure),
      onSubmit: _submit,
    );

    final isWide = MediaQuery.of(context).size.width >= 720;
    return isWide ? _WideLayout(form: form) : _MobileLayout(form: form);
  }
}

// ── Layout web / tablet: 50% imagen | 50% formulario ────────────────────────

class _WideLayout extends StatelessWidget {
  final Widget form;
  const _WideLayout({required this.form});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: const SupportFab(),
      body: Row(
        children: [
          Expanded(
            child: SizedBox.expand(
              child: Image.asset(
                'assets/escritorio.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                const FloatingCirclesBg(),
                const Positioned(
                  top: 8,
                  right: 8,
                  child: SafeArea(child: PreferencesButton()),
                ),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 56, vertical: 48),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: form,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Layout móvil ─────────────────────────────────────────────────────────────

class _MobileLayout extends StatelessWidget {
  final Widget form;
  const _MobileLayout({required this.form});

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: const SupportFab(),
      body: Stack(
        children: [
          SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: screenH * 0.35,
              width: double.infinity,
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white],
                  stops: [0.6, 1.0],
                ).createShader(bounds),
                blendMode: BlendMode.dstOut,
                child: Image.asset(
                  'assets/escritorio.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
            Stack(
              children: [
                const FloatingCirclesBg(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 8),
                  child: form,
                ),
              ],
            ),
          ],
        ),
      ),
          Positioned(
            top: 4,
            right: 8,
            child: SafeArea(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  shape: BoxShape.circle,
                ),
                child: const PreferencesButton(color: AppColors.darkGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Formulario ────────────────────────────────────────────────────────────────

class _LoginForm extends StatelessWidget {
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;
  final bool obscure;
  final bool loading;
  final String? error;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  const _LoginForm({
    required this.emailCtrl,
    required this.passCtrl,
    required this.obscure,
    required this.loading,
    required this.error,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Image.asset('assets/logo.png', height: 80)),
        const SizedBox(height: 8),

        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'BIENVENIDO',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade400,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 28),

        UnderlineField(
          controller: emailCtrl,
          hint: 'Correo electrónico',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 22),

        UnderlineField(
          controller: passCtrl,
          hint: 'Contraseña',
          icon: Icons.lock_outline,
          obscure: obscure,
          onToggleObscure: onToggleObscure,
        ),
        const SizedBox(height: 8),

        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.push('/reset-password'),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              '¿Olvidaste tu contraseña?',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF2E5E1E),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (error != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              border: Border.all(color: const Color(0xFFFECACA)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              error!,
              style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12),
            ),
          ),
          const SizedBox(height: 14),
        ],

        GreenGradientButton(
          label: 'INGRESAR',
          loading: loading,
          onPressed: onSubmit,
        ),
        const SizedBox(height: 28),

        Row(
          children: const [
            Expanded(
              child: _FeatureChip(
                icon: Icons.business_outlined,
                label: 'Multi-\ninstitución',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _FeatureChip(
                icon: Icons.school_outlined,
                label: 'Gestión\nacadémica',
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _FeatureChip(
                icon: Icons.shield_outlined,
                label: 'Acceso\nseguro',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF2E5E1E).withAlpha(23),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFF2E5E1E), size: 16),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

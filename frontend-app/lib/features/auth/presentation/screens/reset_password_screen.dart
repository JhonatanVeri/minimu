// =============================================================================
// Archivo      : lib/features/auth/presentation/screens/reset_password_screen.dart
// Descripción  : Pantalla de recuperación de contraseña con flujo de 3 pasos:
//                0) ingreso de email, 1) confirmación de envío, 2) nueva
//                contraseña (si llega con token por URL). Layout adaptativo
//                ancho / móvil.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : go_router, auth_repository, auth_widgets
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../data/auth_repository.dart';
import '../widgets/auth_widgets.dart';

// -----------------------------------------------------------------------------
// Clase        : ResetPasswordScreen
// Tipo         : StatefulWidget (pantalla)
// Descripción  : Maneja el flujo completo de recuperación de contraseña.
//                Paso 0: solicita email → paso 1: muestra confirmación →
//                paso 2: permite ingresar nueva contraseña con token de URL.
// Atributos    : token — token de restablecimiento recibido por query param
// Uso          : GoRoute(path: '/reset-password', builder: (_, state) =>
//                  ResetPasswordScreen(token: state.uri.queryParameters['token']))
// -----------------------------------------------------------------------------
class ResetPasswordScreen extends StatefulWidget {
  final String? token;
  const ResetPasswordScreen({super.key, this.token});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _repo = AuthRepository();

  // 0 = email input, 1 = check-your-email message, 2 = new password form
  late int _step;

  final _emailCtrl   = TextEditingController();
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool   _loading = false;
  bool   _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _step = widget.token != null ? 2 : 0;
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Ingresa tu correo electrónico');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _repo.requestPasswordReset(email);
      if (!mounted) return;
      setState(() => _step = 1);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Error inesperado. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _confirmReset() async {
    final pass    = _passCtrl.text;
    final confirm = _confirmCtrl.text;
    final token   = widget.token ?? '';

    if (pass.length < 8) {
      setState(() => _error = 'La contraseña debe tener al menos 8 caracteres');
      return;
    }
    if (pass != confirm) {
      setState(() => _error = 'Las contraseñas no coinciden');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await _repo.confirmPasswordReset(token, pass);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Contraseña actualizada. Inicia sesión.'),
          backgroundColor: Color(0xFF2E5E1E),
        ),
      );
      context.go('/login');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Error inesperado. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: Image.asset('assets/logo.png', height: 72)),
        const SizedBox(height: 8),
        _buildDivider(),
        const SizedBox(height: 28),
        if (_step == 0) ..._buildStep0(),
        if (_step == 1) ..._buildStep1(),
        if (_step == 2) ..._buildStep2(),
      ],
    );

    final isWide = MediaQuery.of(context).size.width >= 720;
    return isWide ? _WideLayout(form: form) : _MobileLayout(form: form);
  }

  Widget _buildDivider() {
    final labels = ['RECUPERAR CONTRASEÑA', 'REVISA TU CORREO', 'NUEVA CONTRASEÑA'];
    return Row(children: [
      const Expanded(child: Divider()),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(
          labels[_step],
          style: TextStyle(
              fontSize: 9,
              color: Colors.grey.shade400,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2),
        ),
      ),
      const Expanded(child: Divider()),
    ]);
  }

  // ── Step 0: email ──────────────────────────────────────────────────────────
  List<Widget> _buildStep0() => [
        const Text(
          'Ingresa tu correo y te enviaremos un enlace para restablecer tu contraseña.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6B8070), height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        UnderlineField(
          controller: _emailCtrl,
          hint: 'Correo electrónico',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 24),
        if (_error != null) ...[_ErrorBox(msg: _error!), const SizedBox(height: 14)],
        GreenGradientButton(
            label: 'ENVIAR ENLACE',
            loading: _loading,
            onPressed: _requestReset),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => context.go('/login'),
          child: Text('Volver al inicio de sesión',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
        ),
      ];

  // ── Step 1: email sent confirmation ───────────────────────────────────────
  List<Widget> _buildStep1() => [
        Center(
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
                color: const Color(0xFF2E5E1E).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24)),
            child: const Icon(Icons.mark_email_read_outlined,
                color: Color(0xFF2E5E1E), size: 36),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          '¡Correo enviado!',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D3528)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          'Hemos enviado un enlace de restablecimiento a ${_emailCtrl.text.trim()}. '
          'Haz clic en el enlace del correo para crear tu nueva contraseña.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF6B8070), height: 1.6),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'El enlace expira en 1 hora.',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        TextButton(
          onPressed: () => context.go('/login'),
          child: Text('Volver al inicio de sesión',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
        ),
        TextButton(
          onPressed: _loading ? null : () => setState(() { _step = 0; _error = null; }),
          child: Text('Reintentar con otro correo',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
        ),
      ];

  // ── Step 2: new password (arrived via email link token) ───────────────────
  List<Widget> _buildStep2() => [
        Center(
          child: Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
                color: const Color(0xFF2E5E1E).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(24)),
            child: const Icon(Icons.lock_reset_outlined,
                color: Color(0xFF2E5E1E), size: 36),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Crea tu nueva contraseña',
          style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D3528)),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          'Ingresa y confirma tu nueva contraseña. Debe tener al menos 8 caracteres.',
          style: TextStyle(fontSize: 12, color: Color(0xFF6B8070), height: 1.5),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 28),
        UnderlineField(
          controller: _passCtrl,
          hint: 'Nueva contraseña',
          icon: Icons.lock_outline,
          obscure: _obscure,
          onToggleObscure: () => setState(() => _obscure = !_obscure),
        ),
        const SizedBox(height: 22),
        UnderlineField(
          controller: _confirmCtrl,
          hint: 'Confirmar contraseña',
          icon: Icons.lock_outline,
          obscure: _obscure,
        ),
        const SizedBox(height: 24),
        if (_error != null) ...[_ErrorBox(msg: _error!), const SizedBox(height: 14)],
        GreenGradientButton(
            label: 'ACTUALIZAR CONTRASEÑA',
            loading: _loading,
            onPressed: _confirmReset),
      ];
}

// ── Layout web / tablet: 50% imagen | 50% formulario ─────────────────────────

class _WideLayout extends StatelessWidget {
  final Widget form;
  const _WideLayout({required this.form});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          Expanded(
            child: SizedBox.expand(
              child: Image.asset('assets/contraseña.png', fit: BoxFit.cover),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                const FloatingCirclesBg(),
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

// ── Layout móvil: imagen arriba difuminada hacia abajo, formulario debajo ──────

class _MobileLayout extends StatelessWidget {
  final Widget form;
  const _MobileLayout({required this.form});

  @override
  Widget build(BuildContext context) {
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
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
                  'assets/contraseña.png',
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
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String msg;
  const _ErrorBox({required this.msg});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          border: Border.all(color: const Color(0xFFFECACA)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(msg,
            style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12),
            textAlign: TextAlign.center),
      );
}

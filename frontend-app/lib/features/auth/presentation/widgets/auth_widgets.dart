// =============================================================================
// Archivo      : lib/features/auth/presentation/widgets/auth_widgets.dart
// Descripción  : Widgets reutilizables exclusivos de las pantallas de
//                autenticación: fondo decorativo con círculos flotantes,
//                botón degradado verde, campo de texto con subrayado,
//                y temporizador circular para el OTP.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : dart:math, flutter/material.dart
// =============================================================================

import 'dart:math';
import 'package:flutter/material.dart';

// -----------------------------------------------------------------------------
// Clase        : FloatingCirclesBg
// Tipo         : StatelessWidget (decoración de fondo)
// Descripción  : Fondo de pantalla con círculos semitransparentes dibujados
//                mediante CustomPaint. Se usa en las pantallas de login y OTP.
// Uso          : Stack(children: [const FloatingCirclesBg(), ...content...])
// -----------------------------------------------------------------------------
class FloatingCirclesBg extends StatelessWidget {
  const FloatingCirclesBg({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SizedBox(
      width: size.width,
      height: size.height,
      child: CustomPaint(painter: _CirclesPainter()),
    );
  }
}

class _CirclesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void draw(double x, double y, double r, Color c) {
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        r,
        Paint()..color = c,
      );
    }

    draw(1.1, -0.1, 110, const Color(0xFF2E5E1E).withAlpha(46));
    draw(-0.1, 1.0, 75, const Color(0xFFC9A84C).withAlpha(51));
    draw(0.06, 0.18, 40, const Color(0xFF2E5E1E).withAlpha(33));
    draw(0.92, 0.78, 27, const Color(0xFFC9A84C).withAlpha(46));
    draw(0.86, 0.42, 17, const Color(0xFF2E5E1E).withAlpha(38));
    draw(0.18, 0.70, 14, const Color(0xFFC9A84C).withAlpha(56));
  }

  @override
  bool shouldRepaint(_) => false;
}

class GreenGradientButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  const GreenGradientButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 0,
        ).copyWith(
          backgroundColor: WidgetStateProperty.all(Colors.transparent),
          shadowColor: WidgetStateProperty.all(Colors.transparent),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2E5E1E), Color(0xFF3D7A25)],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2E5E1E).withAlpha(80),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 5,
                top: 5,
                bottom: 5,
                child: Container(
                  width: 42,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(50),
                    shape: BoxShape.circle,
                  ),
                  child: loading
                      ? const Center(
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 18,
                        ),
                ),
              ),
              Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 2.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UnderlineField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType keyboardType;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  const UnderlineField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.obscure = false,
    this.onToggleObscure,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade400),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            style: const TextStyle(fontSize: 13, color: Color(0xFF444444)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade300, fontSize: 13),
              border: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFE4E4E4)),
              ),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFE4E4E4)),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Color(0xFF2E5E1E), width: 1.5),
              ),
              filled: false,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
              suffixIcon: onToggleObscure != null
                  ? IconButton(
                      icon: Icon(
                        obscure ? Icons.visibility_off : Icons.visibility,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                      onPressed: onToggleObscure,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

class CircularTimer extends StatelessWidget {
  final double pct;
  final String label;
  final Color color;

  const CircularTimer({
    super.key,
    required this.pct,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: CustomPaint(
        painter: _TimerPainter(pct: pct, color: color),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  final double pct;
  final Color color;
  const _TimerPainter({required this.pct, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    canvas.drawCircle(
      center, radius,
      Paint()
        ..color = const Color(0xFFE5E7EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * pct,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_TimerPainter old) =>
      old.pct != pct || old.color != color;
}

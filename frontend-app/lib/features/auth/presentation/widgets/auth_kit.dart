// =============================================================================
// Archivo      : lib/features/auth/presentation/widgets/auth_kit.dart
// Descripción  : Piezas de las pantallas de autenticación con el estilo Glass
//                Design Pro: AuthShell (imagen original + formulario glass),
//                AuthLogo, banners de error/bloqueo, OtpField por casillas,
//                reglas y medidor de contraseña, y CountdownController.
// =============================================================================

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/glass_theme.dart';
import '../../../../shared/widgets/glass/glass.dart';
import '../../../../shared/widgets/preferences_button.dart';
import '../../domain/auth_validators.dart';

/// Cuenta regresiva en segundos. Notifica cada segundo; se cancela en dispose.
class CountdownController extends ChangeNotifier {
  int _remaining = 0;
  Timer? _timer;

  int get remaining => _remaining;
  bool get done => _remaining <= 0;

  void start(int seconds) {
    _timer?.cancel();
    _remaining = seconds < 0 ? 0 : seconds;
    notifyListeners();
    if (_remaining == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      _remaining--;
      if (_remaining <= 0) {
        _remaining = 0;
        t.cancel();
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Layout de dos paneles (≥ 900 px) o cabecera + tarjeta (móvil). La imagen
/// original se conserva: solo se enmarca y se le superpone un degradado verde.
class AuthShell extends StatelessWidget {
  final String image;
  final String? caption;
  final bool imageRight;
  final Widget? floatingActionButton;
  final Widget child;

  const AuthShell({
    super.key,
    required this.image,
    required this.child,
    this.caption,
    this.imageRight = false,
    this.floatingActionButton,
  });

  Widget _imagePanel(BuildContext context, {Alignment alignment = Alignment.center}) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(image, fit: BoxFit.cover, alignment: alignment),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color.fromRGBO(29, 53, 40, 0.85),
                Color.fromRGBO(46, 94, 30, 0.25),
                Color.fromRGBO(46, 94, 30, 0.10),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.9, -1),
              radius: 0.9,
              colors: [
                const Color.fromRGBO(201, 168, 76, 0.22),
                const Color.fromRGBO(201, 168, 76, 0).withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 900;

    final formCard = GlassSurface(
      variant: GlassVariant.strong,
      radius: AppRadius.xl,
      padding: EdgeInsets.all(wide ? AppSpacing.xxl : AppSpacing.xl),
      child: child,
    );

    Widget body;
    if (wide) {
      final imageSide = Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _imagePanel(context),
              if (caption != null)
                Positioned(
                  left: AppSpacing.xl,
                  right: AppSpacing.xl,
                  bottom: AppSpacing.xl,
                  child: GlassSurface(
                    variant: GlassVariant.subtle,
                    blur: false,
                    radius: AppRadius.lg,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
                    child: Text(
                      caption!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
      final formSide = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: formCard,
          ),
        ),
      );
      body = Row(
        children: [
          Expanded(child: imageRight ? formSide : imageSide),
          Expanded(child: imageRight ? imageSide : formSide),
        ],
      );
    } else {
      const headerH = 220.0;
      body = SingleChildScrollView(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: headerH,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(AppRadius.xl)),
                child: _imagePanel(context, alignment: const Alignment(0, -0.6)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, headerH - 48, AppSpacing.lg, AppSpacing.xxl),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: formCard,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: g.bgBase,
      floatingActionButton: floatingActionButton,
      body: GlassBackground(
        child: Stack(
          children: [
            Positioned.fill(child: body),
            Positioned(
              top: AppSpacing.xs,
              right: AppSpacing.sm,
              child: SafeArea(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: g.surfaceStrong,
                    shape: BoxShape.circle,
                    border: Border.all(color: g.border),
                  ),
                  child: PreferencesButton(color: g.foreground),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthLogo extends StatelessWidget {
  final String? tagline;
  final double height;
  const AuthLogo({super.key, this.tagline, this.height = 84});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Column(
      children: [
        Image.asset('assets/logo.png', height: height),
        if (tagline != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            tagline!.toUpperCase(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
              color: g.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}

class AuthHeading extends StatelessWidget {
  final String title;
  final String? subtitle;
  const AuthHeading({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.w800, color: g.foreground),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: g.mutedForeground, height: 1.4),
          ),
        ],
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String? title;
  final String message;
  const _Banner({required this.icon, required this.color, required this.message, this.title});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(title!,
                        style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w800,
                            fontSize: 13)),
                  Text(message,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          height: 1.35)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error de formulario (se anuncia a lectores de pantalla).
class FormErrorBanner extends StatelessWidget {
  final String message;
  const FormErrorBanner(this.message, {super.key});

  @override
  Widget build(BuildContext context) => _Banner(
        icon: Icons.error_outline,
        color: GlassTheme.of(context).danger,
        message: message,
      );
}

/// Aviso destacado del bloqueo temporal de la cuenta (5 intentos → 15 min).
class LockoutBanner extends StatelessWidget {
  final String title;
  final String message;
  const LockoutBanner({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) => _Banner(
        icon: Icons.shield_outlined,
        color: GlassTheme.of(context).warning,
        title: title,
        message: message,
      );
}

/// Casillas de código OTP. Un TextField invisible captura teclado, pegado y
/// autocompletado del sistema; las casillas solo muestran el estado.
class OtpField extends StatefulWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;
  final bool enabled;
  final bool invalid;
  final bool autofocus;
  final String semanticLabel;

  const OtpField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.onCompleted,
    this.length = 6,
    this.enabled = true,
    this.invalid = false,
    this.autofocus = true,
  });

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.value);
  final FocusNode _focus = FocusNode();
  String _lastCompleted = '';

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(OtpField old) {
    super.didUpdateWidget(old);
    if (widget.value != _ctrl.text) {
      _ctrl.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
      if (widget.value.length < widget.length) _lastCompleted = '';
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _handle(String raw) {
    final clean = sanitizeOtp(raw, widget.length);
    if (clean != raw) {
      _ctrl.value = TextEditingValue(
        text: clean,
        selection: TextSelection.collapsed(offset: clean.length),
      );
    }
    widget.onChanged(clean);
    if (clean.length == widget.length && clean != _lastCompleted) {
      _lastCompleted = clean;
      widget.onCompleted?.call(clean);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final text = widget.value;
    final active = _focus.hasFocus ? text.length.clamp(0, widget.length - 1) : -1;

    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _focus.requestFocus(),
        child: SizedBox(
          height: 60,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < widget.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 48),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          height: 56,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i < text.length
                                ? g.primary.withValues(alpha: 0.12)
                                : g.surfaceSubtle,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(
                              color: widget.invalid
                                  ? g.danger
                                  : i == active
                                      ? g.ring
                                      : i < text.length
                                          ? g.primary.withValues(alpha: 0.6)
                                          : g.edge.withValues(alpha: 0.25),
                              width: i == active || widget.invalid ? 2 : 1,
                            ),
                          ),
                          child: Text(
                            i < text.length ? text[i] : '',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: g.foreground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // Campo real: invisible, ocupa toda el área para recibir foco/pegado.
              Positioned.fill(
                child: Opacity(
                  opacity: 0.0,
                  child: TextField(
                    controller: _ctrl,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    autofocus: widget.autofocus,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    showCursor: false,
                    enableSuggestions: false,
                    autocorrect: false,
                    style: const TextStyle(color: Colors.transparent),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                      filled: false,
                    ),
                    onChanged: _handle,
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

class RuleList extends StatelessWidget {
  final List<(bool ok, String label)> rules;
  const RuleList({super.key, required this.rules});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (ok, label) in rules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ok ? g.success : Colors.transparent,
                    border: Border.all(
                        color: ok ? g.success : g.mutedForeground.withValues(alpha: 0.5)),
                  ),
                  child: ok
                      ? Icon(Icons.check, size: 12, color: g.bgBase)
                      : null,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: ok ? FontWeight.w700 : FontWeight.w500,
                    color: ok ? g.success : g.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class StrengthMeter extends StatelessWidget {
  final int score; // 0..4
  final String label;
  final String text;
  const StrengthMeter(
      {super.key, required this.score, required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final color = switch (score) {
      <= 1 => g.danger,
      2 => g.warning,
      3 => g.primary,
      _ => g.success,
    };
    return Semantics(
      label: '$label: $text',
      value: '$score/4',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: g.mutedForeground)),
              Text(text,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: g.mutedForeground)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < score
                          ? color
                          : g.mutedForeground.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

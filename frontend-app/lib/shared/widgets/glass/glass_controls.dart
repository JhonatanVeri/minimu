// =============================================================================
// Archivo      : lib/shared/widgets/glass/glass_controls.dart
// Descripción  : Controles glass: GlassButton y GlassTextField. Alto mínimo
//                44 px, foco visible (anillo dorado) y estado de carga.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/glass_theme.dart';

enum GlassButtonVariant { primary, accent, glass }

class GlassButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final GlassButtonVariant variant;
  final bool loading;
  final bool expand;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = GlassButtonVariant.primary,
    this.loading = false,
    this.expand = true,
  });

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  bool _focused = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final (bg, fg) = switch (widget.variant) {
      GlassButtonVariant.primary => (g.primary, g.onPrimary),
      GlassButtonVariant.accent => (g.accent, g.onAccent),
      GlassButtonVariant.glass => (g.surfaceSubtle, g.foreground),
    };
    final radius = BorderRadius.circular(AppRadius.md);

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.loading)
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        else if (widget.icon != null)
          Icon(widget.icon, size: 18, color: fg),
        if (widget.loading || widget.icon != null)
          const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            widget.label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: widget.onPressed == null ? 0.5 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: _focused ? g.ring : Colors.transparent,
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(2),
          child: Material(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md - 2),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _enabled ? widget.onPressed : null,
              onFocusChange: (v) => setState(() => _focused = v),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kMinTouchTarget),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.md,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final IconData? icon;
  final bool obscure;
  final String? errorText;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final bool enabled;
  final int maxLines;

  /// Texto accesible del botón mostrar/ocultar contraseña.
  final String? toggleObscureLabel;

  const GlassTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.icon,
    this.obscure = false,
    this.errorText,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.inputFormatters,
    this.enabled = true,
    this.maxLines = 1,
    this.toggleObscureLabel,
  });

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  late bool _hidden = widget.obscure;

  OutlineInputBorder _border(Color c, {double w = 1}) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      enabled: widget.enabled,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      style: TextStyle(color: g.foreground, fontSize: 15),
      cursorColor: g.primary,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.errorText,
        filled: true,
        fillColor: g.surfaceSubtle,
        labelStyle: TextStyle(color: g.mutedForeground),
        hintStyle: TextStyle(color: g.mutedForeground.withValues(alpha: 0.8)),
        errorStyle: TextStyle(color: g.danger),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, size: 20, color: g.mutedForeground),
        suffixIcon: widget.obscure
            ? IconButton(
                tooltip: widget.toggleObscureLabel,
                icon: Icon(
                  _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                  color: g.mutedForeground,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: _border(g.border),
        enabledBorder: _border(g.edge.withValues(alpha: 0.25)),
        focusedBorder: _border(g.ring, w: 2),
        errorBorder: _border(g.danger),
        focusedErrorBorder: _border(g.danger, w: 2),
      ),
    );
  }
}

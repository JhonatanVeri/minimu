// =============================================================================
// Archivo      : lib/shared/widgets/glass/glass_surface.dart
// Descripción  : Superficie base "glass" (GlassSurface / GlassCard) y fondo
//                mesh (GlassBackground).
// Rendimiento  : BackdropFilter siempre dentro de ClipRRect. En ítems
//                repetidos de listas largas usa `blur: false` (translúcido sin
//                desenfoque). Con "alto contraste" del sistema se usa la
//                superficie sólida y no se desenfoca.
// =============================================================================

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/glass_theme.dart';

enum GlassVariant { subtle, normal, strong }

class GlassSurface extends StatelessWidget {
  final Widget? child;
  final GlassVariant variant;
  final double radius;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry padding;
  final bool blur;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const GlassSurface({
    super.key,
    this.child,
    this.variant = GlassVariant.normal,
    this.radius = AppRadius.lg,
    this.borderRadius,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.blur = true,
    this.onTap,
    this.semanticLabel,
  });

  double _sigma() => switch (variant) {
        GlassVariant.subtle => AppBlur.sm,
        GlassVariant.normal => AppBlur.md,
        GlassVariant.strong => AppBlur.lg,
      };

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    final highContrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final r = borderRadius ?? BorderRadius.circular(radius);

    final fill = highContrast
        ? g.fallback
        : switch (variant) {
            GlassVariant.subtle => g.surfaceSubtle,
            GlassVariant.normal => g.surface,
            GlassVariant.strong => g.surfaceStrong,
          };

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: r,
        border: Border.all(
          color: highContrast ? g.foreground : g.border,
        ),
      ),
      child: child,
    );

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          focusColor: g.ring.withValues(alpha: 0.18),
          child: content,
        ),
      );
    }

    if (blur && !highContrast) {
      final sigma = _sigma();
      content = ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: content,
        ),
      );
    } else {
      content = ClipRRect(borderRadius: r, child: content);
    }

    // La sombra va fuera del recorte para que no se corte.
    return Semantics(
      container: true,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          boxShadow: [
            BoxShadow(
              color: g.shadow,
              blurRadius: 32,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: content,
      ),
    );
  }
}

/// Tarjeta glass estándar.
class GlassCard extends GlassSurface {
  const GlassCard({
    super.key,
    super.child,
    super.variant,
    super.radius,
    super.borderRadius,
    super.padding,
    super.blur,
    super.onTap,
    super.semanticLabel,
  });
}

/// Fondo mesh (verde bosque, verde claro y destellos dorados muy sutiles) para
/// que el blur tenga algo que difuminar. Úsalo bajo Scaffold con fondo
/// transparente.
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  static const _centers = [
    Alignment(-0.85, -1.0),
    Alignment(1.0, -0.9),
    Alignment(0.7, 1.0),
    Alignment(-1.0, 1.0),
  ];

  @override
  Widget build(BuildContext context) {
    final g = GlassTheme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: g.bgBase),
        for (var i = 0; i < g.mesh.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: _centers[i],
                radius: 1.0,
                colors: [g.mesh[i], g.mesh[i].withValues(alpha: 0)],
              ),
            ),
          ),
        child,
      ],
    );
  }
}

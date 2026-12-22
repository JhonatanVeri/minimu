// =============================================================================
// Archivo      : lib/core/theme/glass_theme.dart
// Descripción  : ThemeExtension con las superficies translúcidas (glass), el
//                fondo mesh y los colores de estado, en claro y oscuro. Los
//                valores reflejan los tokens --glass-* de globals.css (web).
// Uso          : final g = GlassTheme.of(context);
// =============================================================================

import 'package:flutter/material.dart';

@immutable
class GlassTheme extends ThemeExtension<GlassTheme> {
  // Superficies (con alfa)
  final Color surfaceSubtle;
  final Color surface;
  final Color surfaceStrong;
  final Color fallback; // sólido: alto contraste / sin blur
  final Color border;
  final Color edge;
  final Color highlight;
  final Color shadow;

  // Texto y marca
  final Color foreground;
  final Color mutedForeground;
  final Color primary;
  final Color onPrimary;
  final Color accent;
  final Color onAccent;
  final Color ring;

  // Estados
  final Color success;
  final Color warning;
  final Color info;
  final Color danger;

  // Fondo mesh
  final Color bgBase;
  final List<Color> mesh; // 4 destellos: verde bosque, dorado, verde claro, verde oscuro

  const GlassTheme({
    required this.surfaceSubtle,
    required this.surface,
    required this.surfaceStrong,
    required this.fallback,
    required this.border,
    required this.edge,
    required this.highlight,
    required this.shadow,
    required this.foreground,
    required this.mutedForeground,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.ring,
    required this.success,
    required this.warning,
    required this.info,
    required this.danger,
    required this.bgBase,
    required this.mesh,
  });

  static const light = GlassTheme(
    surfaceSubtle: Color.fromRGBO(255, 255, 255, 0.45),
    surface: Color.fromRGBO(255, 255, 255, 0.62),
    surfaceStrong: Color.fromRGBO(255, 255, 255, 0.78),
    fallback: Color(0xFFF7FAF6),
    border: Color.fromRGBO(255, 255, 255, 0.70),
    edge: Color.fromRGBO(29, 53, 40, 0.08),
    highlight: Color.fromRGBO(255, 255, 255, 0.75),
    shadow: Color.fromRGBO(29, 53, 40, 0.10),
    foreground: Color(0xFF14210F),
    mutedForeground: Color(0xFF3F4D3F),
    primary: Color(0xFF2E5E1E),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFC9A84C),
    onAccent: Color(0xFF1D3528),
    ring: Color(0xFF5C4711),
    success: Color(0xFF1B5E20),
    warning: Color(0xFF6B5314),
    info: Color(0xFF124A86),
    danger: Color(0xFFA01D12),
    bgBase: Color(0xFFEEF3EC),
    mesh: [
      Color.fromRGBO(46, 94, 30, 0.24),
      Color.fromRGBO(201, 168, 76, 0.16),
      Color.fromRGBO(79, 154, 53, 0.20),
      Color.fromRGBO(29, 53, 40, 0.16),
    ],
  );

  static const dark = GlassTheme(
    surfaceSubtle: Color.fromRGBO(22, 40, 20, 0.35),
    surface: Color.fromRGBO(22, 40, 20, 0.45),
    surfaceStrong: Color.fromRGBO(22, 40, 20, 0.55),
    fallback: Color(0xFF142011),
    border: Color.fromRGBO(255, 255, 255, 0.14),
    edge: Color.fromRGBO(0, 0, 0, 0.35),
    highlight: Color.fromRGBO(255, 255, 255, 0.10),
    shadow: Color.fromRGBO(0, 0, 0, 0.45),
    foreground: Color(0xFFEEF3EC),
    mutedForeground: Color(0xFFA6BBA3),
    primary: Color(0xFF5FAE42),
    onPrimary: Color(0xFF08110A),
    accent: Color(0xFFC9A84C),
    onAccent: Color(0xFF14210F),
    ring: Color(0xFFC9A84C),
    success: Color(0xFF6FCF73),
    warning: Color(0xFFE3C46B),
    info: Color(0xFF6FB1F0),
    danger: Color(0xFFFCA5A5),
    bgBase: Color(0xFF0A110A),
    mesh: [
      Color.fromRGBO(46, 94, 30, 0.38),
      Color.fromRGBO(201, 168, 76, 0.10),
      Color.fromRGBO(79, 154, 53, 0.22),
      Color.fromRGBO(29, 53, 40, 0.55),
    ],
  );

  static GlassTheme of(BuildContext context) =>
      Theme.of(context).extension<GlassTheme>() ??
      (Theme.of(context).brightness == Brightness.dark ? dark : light);

  @override
  GlassTheme copyWith() => this;

  @override
  GlassTheme lerp(ThemeExtension<GlassTheme>? other, double t) {
    if (other is! GlassTheme) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return GlassTheme(
      surfaceSubtle: l(surfaceSubtle, other.surfaceSubtle),
      surface: l(surface, other.surface),
      surfaceStrong: l(surfaceStrong, other.surfaceStrong),
      fallback: l(fallback, other.fallback),
      border: l(border, other.border),
      edge: l(edge, other.edge),
      highlight: l(highlight, other.highlight),
      shadow: l(shadow, other.shadow),
      foreground: l(foreground, other.foreground),
      mutedForeground: l(mutedForeground, other.mutedForeground),
      primary: l(primary, other.primary),
      onPrimary: l(onPrimary, other.onPrimary),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      ring: l(ring, other.ring),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      info: l(info, other.info),
      danger: l(danger, other.danger),
      bgBase: l(bgBase, other.bgBase),
      mesh: [for (var i = 0; i < mesh.length; i++) l(mesh[i], other.mesh[i])],
    );
  }
}

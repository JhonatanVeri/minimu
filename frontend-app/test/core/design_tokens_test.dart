import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/core/theme/app_tokens.dart';
import 'package:minimu_app/core/theme/glass_theme.dart';

Color over(Color top, Color bottom) {
  final a = top.a;
  return Color.from(
    alpha: 1,
    red: top.r * a + bottom.r * (1 - a),
    green: top.g * a + bottom.g * (1 - a),
    blue: top.b * a + bottom.b * (1 - a),
  );
}

double lum(Color c) {
  double f(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
}

double ratio(Color a, Color b) {
  final l1 = lum(a), l2 = lum(b);
  final hi = math.max(l1, l2), lo = math.min(l1, l2);
  return (hi + 0.05) / (lo + 0.05);
}

/// Peores fondos del mesh: base, cada destello sobre la base y todos juntos.
List<Color> backdrops(GlassTheme g) => [
      g.bgBase,
      for (final m in g.mesh) over(m, g.bgBase),
      g.mesh.fold(g.bgBase, (acc, m) => over(m, acc)),
    ];

double worst(GlassTheme g, Color fg) {
  var min = double.infinity;
  for (final s in [g.surfaceSubtle, g.surface, g.surfaceStrong]) {
    for (final b in backdrops(g)) {
      min = math.min(min, ratio(fg, over(s, b)));
    }
  }
  return min;
}

void main() {
  group('escala de tokens', () {
    test('radios 12/16/24/28', () {
      expect([AppRadius.sm, AppRadius.md, AppRadius.lg, AppRadius.xl],
          [12, 16, 24, 28]);
    });
    test('espaciado 4/8/12/16/24/32', () {
      expect([
        AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.xxl
      ], [4, 8, 12, 16, 24, 32]);
    });
    test('blur 8/16/24 y táctil mínimo 44', () {
      expect([AppBlur.sm, AppBlur.md, AppBlur.lg], [8, 16, 24]);
      expect(kMinTouchTarget, 44);
    });
    test('opacidades de superficie dentro de lo especificado', () {
      expect(GlassTheme.light.surface.a, inInclusiveRange(0.55, 0.75));
      expect(GlassTheme.light.surfaceStrong.a, lessThanOrEqualTo(0.78));
      expect(GlassTheme.dark.surfaceSubtle.a, greaterThanOrEqualTo(0.35));
      expect(GlassTheme.dark.surfaceStrong.a, lessThanOrEqualTo(0.55));
    });
  });

  group('AppTheme', () {
    test('light y dark incluyen la extensión glass correcta', () {
      expect(AppTheme.light.extension<GlassTheme>(), GlassTheme.light);
      expect(AppTheme.dark.extension<GlassTheme>(), GlassTheme.dark);
    });
    test('usan Plus Jakarta Sans', () {
      expect(AppTheme.light.textTheme.bodyMedium?.fontFamily, kFontFamily);
      expect(AppTheme.dark.textTheme.bodyMedium?.fontFamily, kFontFamily);
    });
    test('lerp entre claro y oscuro interpola', () {
      final mid = GlassTheme.light.lerp(GlassTheme.dark, 0.5);
      expect(mid.bgBase, Color.lerp(GlassTheme.light.bgBase, GlassTheme.dark.bgBase, 0.5));
      expect(GlassTheme.light.lerp(null, 0.5), GlassTheme.light);
    });
  });

  for (final entry in {'claro': GlassTheme.light, 'oscuro': GlassTheme.dark}.entries) {
    group('contraste AA — ${entry.key}', () {
      final g = entry.value;
      test('texto principal y atenuado sobre glass ≥ 4.5', () {
        expect(worst(g, g.foreground), greaterThanOrEqualTo(4.5));
        expect(worst(g, g.mutedForeground), greaterThanOrEqualTo(4.5));
      });
      test('botones primario y de acento ≥ 4.5', () {
        expect(ratio(g.onPrimary, g.primary), greaterThanOrEqualTo(4.5));
        expect(ratio(g.onAccent, g.accent), greaterThanOrEqualTo(4.5));
      });
      test('estados legibles sobre glass ≥ 4.5', () {
        for (final c in [g.success, g.warning, g.info, g.danger]) {
          expect(worst(g, c), greaterThanOrEqualTo(4.5));
        }
      });
      test('anillo de foco ≥ 3:1 con el fondo', () {
        for (final b in backdrops(g)) {
          expect(ratio(g.ring, b), greaterThanOrEqualTo(3));
        }
      });
    });
  }

  group('paridad con la web (globals.css)', () {
    final file = File('../frontend-web/app/globals.css');
    final css = file.existsSync() ? file.readAsStringSync() : null;

    String hex(Color c) =>
        '#${c.toARGB32().toRadixString(16).substring(2).toLowerCase()}';

    String? token(String block, String name) {
      final b = RegExp('$block\\s*\\{([\\s\\S]*?)\\n\\}').firstMatch(css!)?.group(1);
      return RegExp('--$name:\\s*([^;\\s]+)').firstMatch(b ?? '')?.group(1)?.toLowerCase();
    }

    test('colores de marca y texto coinciden en claro', () {
      if (css == null) return; // CI sin el árbol completo
      final g = GlassTheme.light;
      expect(token('@theme', 'color-primary'), hex(g.primary));
      expect(token('@theme', 'color-accent'), hex(g.accent));
      expect(token('@theme', 'color-foreground'), hex(g.foreground));
      expect(token('@theme', 'color-muted-foreground'), hex(g.mutedForeground));
      expect(token('@theme', 'color-ring'), hex(g.ring));
      expect(token(':root', 'app-bg-base'), hex(g.bgBase));
    });

    test('colores coinciden en oscuro', () {
      if (css == null) return;
      final g = GlassTheme.dark;
      expect(token(r'\.dark', 'color-primary'), hex(g.primary));
      expect(token(r'\.dark', 'color-foreground'), hex(g.foreground));
      expect(token(r'\.dark', 'color-muted-foreground'), hex(g.mutedForeground));
      expect(token(r'\.dark', 'color-ring'), hex(g.ring));
      expect(token(r'\.dark', 'app-bg-base'), hex(g.bgBase));
    });

    test('radios y blur coinciden', () {
      if (css == null) return;
      expect(token('@theme', 'radius-sm'), '0.75rem');
      expect(token('@theme', 'radius-md'), '1rem');
      expect(token('@theme', 'radius-lg'), '1.5rem');
      expect(token('@theme', 'radius-xl'), '1.75rem');
      expect(token(':root', 'glass-blur-sm'), '${AppBlur.sm.toInt()}px');
      expect(token(':root', 'glass-blur-md'), '${AppBlur.md.toInt()}px');
      expect(token(':root', 'glass-blur-lg'), '${AppBlur.lg.toInt()}px');
    });
  });
}

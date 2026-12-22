// =============================================================================
// Archivo      : lib/core/theme/app_tokens.dart
// Descripción  : Tokens de diseño "Glass Design Pro" compartidos con la web
//                (frontend-web/app/globals.css). Si cambias un valor aquí,
//                cámbialo allá: test/core/design_parity_test.dart lo verifica.
// =============================================================================

/// Escala de radios (rounded-sm/md/lg/xl en la web).
class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 28;
}

/// Escala de espaciado (p-1 … p-8 en la web).
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// Radios de desenfoque del vidrio (--glass-blur-sm/md/lg en la web).
class AppBlur {
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
}

/// Tamaño mínimo táctil recomendado.
const double kMinTouchTarget = 44;

/// Familia tipográfica empaquetada en assets/fonts.
const String kFontFamily = 'PlusJakartaSans';

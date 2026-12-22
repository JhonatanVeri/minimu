// =============================================================================
// Archivo      : lib/core/theme/app_theme.dart
// Descripción  : Define la paleta de colores corporativa (verde oscuro + dorado)
//                y el ThemeData Material 3 global utilizado en toda la app.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter/material.dart
// =============================================================================

import 'package:flutter/material.dart';
import 'app_tokens.dart';
import 'glass_theme.dart';

// -----------------------------------------------------------------------------
// Clase        : AppColors
// Tipo         : Clase de constantes de color
// Descripción  : Paleta corporativa de MINIMU. Todos los widgets deben
//                referenciar estos colores en lugar de usar literales
//                hexadecimales, para facilitar un cambio de marca global.
// Atributos    : darkGreen   — verde oscuro principal (#1D3528)
//                mediumGreen — verde medio para acciones y bordes (#2E5E1E)
//                lightGreen  — fondo verde muy suave (#F0F7EB)
//                gold        — dorado para acentos y roles (#C9A84C)
//                bgPage      — fondo general de páginas (#F3F5F2)
//                textMuted   — texto secundario / placeholders (#6B8070)
// Uso          : color: AppColors.darkGreen
// -----------------------------------------------------------------------------
class AppColors {
  static const darkGreen   = Color(0xFF1D3528);
  static const mediumGreen = Color(0xFF2E5E1E);
  static const lightGreen  = Color(0xFFF0F7EB);
  static const gold        = Color(0xFFC9A84C);
  static const bgPage      = Color(0xFFF3F5F2);
  static const textMuted   = Color(0xFF6B8070);
}

// -----------------------------------------------------------------------------
// Clase        : AppTheme
// Tipo         : Clase de tema (getter estático)
// Descripción  : Provee el ThemeData Material 3 unificado con la paleta
//                AppColors. Configura AppBar, botones, inputs, tarjetas,
//                chips, divisores y tipografía de forma centralizada.
// Atributos    : light — ThemeData con seedColor mediumGreen y secondary gold
// Uso          : theme: AppTheme.light  (en MaterialApp)
// -----------------------------------------------------------------------------
class AppTheme {
  // Tema oscuro base; el acabado glass completo llega en la Fase 1.
  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: kFontFamily,
    extensions: const [GlassTheme.dark],
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mediumGreen,
      brightness: Brightness.dark,
      primary: const Color(0xFF5FAE42),
      onPrimary: const Color(0xFF08110A),
      secondary: AppColors.gold,
      surface: const Color(0xFF142011),
      onSurface: const Color(0xFFEEF3EC),
    ),
    scaffoldBackgroundColor: const Color(0xFF0A110A),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F1D0A),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF142011),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A3D25)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A3D25)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.gold, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: const Color(0xFF142011),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF2A3D25)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFF2A3D25), thickness: 1),
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: kFontFamily,
    extensions: const [GlassTheme.light],
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mediumGreen,
      primary: AppColors.mediumGreen,
      onPrimary: Colors.white,
      secondary: AppColors.gold,
      surface: Colors.white,
      onSurface: AppColors.darkGreen,
    ),
    scaffoldBackgroundColor: AppColors.bgPage,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.white,
        letterSpacing: 0.2,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mediumGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E7E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E7E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: AppColors.mediumGreen, width: 2),
      ),
      hintStyle: const TextStyle(color: Color(0xFFB0BDB5), fontSize: 13),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shadowColor: Colors.black.withAlpha(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5EDE5)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.mediumGreen,
      labelStyle:
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE0E7E0)),
      ),
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    dividerTheme: const DividerThemeData(
      color: Color(0xFFEAF0EA),
      thickness: 1,
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.darkGreen,
          fontSize: 22),
      titleLarge: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.darkGreen,
          fontSize: 18),
      titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.darkGreen,
          fontSize: 15),
      bodyMedium: TextStyle(color: AppColors.darkGreen, fontSize: 14),
      bodySmall:
          TextStyle(color: AppColors.textMuted, fontSize: 12),
    ),
  );
}

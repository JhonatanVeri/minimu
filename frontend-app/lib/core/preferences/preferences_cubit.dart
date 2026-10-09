// =============================================================================
// Archivo      : lib/core/preferences/preferences_cubit.dart
// Descripción  : Estado global de idioma (es/en/fr/pt) y tema (claro/oscuro/
//                sistema). Se persiste en shared_preferences; al iniciar sesión
//                se aplican las preferencias guardadas en la cuenta del usuario.
// Dependencias : flutter_bloc, shared_preferences, intl
// =============================================================================

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

const supportedLanguageCodes = ['es', 'en', 'fr', 'pt'];
const defaultLanguageCode = 'es';

const _kLocale = 'pref_locale';
const _kTheme = 'pref_theme';

/// Elige el idioma a partir del código del dispositivo; cae en español.
String resolveLanguageCode(String? code) {
  final base = code?.toLowerCase().split(RegExp('[-_]')).first;
  return supportedLanguageCodes.contains(base) ? base! : defaultLanguageCode;
}

ThemeMode themeModeFromString(String? value) => switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

String themeModeToString(ThemeMode mode) => switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };

class PreferencesState {
  final Locale locale;
  final ThemeMode themeMode;
  const PreferencesState({required this.locale, required this.themeMode});

  PreferencesState copyWith({Locale? locale, ThemeMode? themeMode}) =>
      PreferencesState(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
      );
}

class PreferencesCubit extends Cubit<PreferencesState> {
  final SharedPreferences _prefs;

  PreferencesCubit._(this._prefs, PreferencesState initial) : super(initial) {
    Intl.defaultLocale = initial.locale.languageCode;
  }

  /// Lee lo guardado en el dispositivo; sin dato, detecta el idioma del
  /// teléfono (con respaldo en español) y usa el tema del sistema.
  static Future<PreferencesCubit> load({String? deviceLocale}) async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesCubit.withPrefs(prefs, deviceLocale: deviceLocale);
  }

  factory PreferencesCubit.withPrefs(SharedPreferences prefs,
      {String? deviceLocale}) {
    final code = resolveLanguageCode(
        prefs.getString(_kLocale) ?? deviceLocale ?? PlatformDispatcher.instance.locale.languageCode);
    return PreferencesCubit._(
      prefs,
      PreferencesState(
        locale: Locale(code),
        themeMode: themeModeFromString(prefs.getString(_kTheme)),
      ),
    );
  }

  Future<void> setLocale(String code) async {
    final resolved = resolveLanguageCode(code);
    Intl.defaultLocale = resolved;
    emit(state.copyWith(locale: Locale(resolved)));
    await _prefs.setString(_kLocale, resolved);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _prefs.setString(_kTheme, themeModeToString(mode));
  }

  /// Aplica las preferencias guardadas en la cuenta (tras iniciar sesión).
  Future<void> applyFromAccount({String? language, String? theme}) async {
    if (language != null && supportedLanguageCodes.contains(language)) {
      await setLocale(language);
    }
    if (theme != null) await setThemeMode(themeModeFromString(theme));
  }
}

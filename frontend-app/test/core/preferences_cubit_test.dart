import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/preferences/preferences_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<PreferencesCubit> _cubit(
    [Map<String, Object> initial = const {}, String? device]) async {
  SharedPreferences.setMockInitialValues(initial);
  return PreferencesCubit.load(deviceLocale: device);
}

void main() {
  group('resolveLanguageCode', () {
    test('acepta los 4 idiomas, con región', () {
      expect(resolveLanguageCode('en_US'), 'en');
      expect(resolveLanguageCode('pt-BR'), 'pt');
      expect(resolveLanguageCode('FR'), 'fr');
      expect(resolveLanguageCode('es'), 'es');
    });
    test('cae en español si no es soportado o es nulo', () {
      expect(resolveLanguageCode('de'), 'es');
      expect(resolveLanguageCode(null), 'es');
      expect(resolveLanguageCode(''), 'es');
    });
  });

  group('themeMode', () {
    test('ida y vuelta', () {
      for (final m in ThemeMode.values) {
        expect(themeModeFromString(themeModeToString(m)), m);
      }
    });
    test('valor desconocido → sistema', () {
      expect(themeModeFromString('sepia'), ThemeMode.system);
      expect(themeModeFromString(null), ThemeMode.system);
    });
  });

  group('PreferencesCubit', () {
    test('sin datos guardados usa el idioma del dispositivo y tema sistema',
        () async {
      final c = await _cubit({}, 'fr');
      expect(c.state.locale.languageCode, 'fr');
      expect(c.state.themeMode, ThemeMode.system);
    });

    test('dispositivo no soportado → español', () async {
      final c = await _cubit({}, 'ja');
      expect(c.state.locale.languageCode, 'es');
    });

    test('lo guardado tiene prioridad sobre el dispositivo', () async {
      final c = await _cubit({'pref_locale': 'pt', 'pref_theme': 'dark'}, 'en');
      expect(c.state.locale.languageCode, 'pt');
      expect(c.state.themeMode, ThemeMode.dark);
    });

    test('setLocale y setThemeMode persisten', () async {
      final c = await _cubit();
      await c.setLocale('en');
      await c.setThemeMode(ThemeMode.light);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pref_locale'), 'en');
      expect(prefs.getString('pref_theme'), 'light');
      expect(c.state.locale.languageCode, 'en');
      expect(c.state.themeMode, ThemeMode.light);
    });

    test('setLocale con código inválido cae en español', () async {
      final c = await _cubit({}, 'en');
      await c.setLocale('xx');
      expect(c.state.locale.languageCode, 'es');
    });

    test('applyFromAccount aplica idioma y tema de la cuenta', () async {
      final c = await _cubit({}, 'es');
      await c.applyFromAccount(language: 'pt', theme: 'dark');
      expect(c.state.locale.languageCode, 'pt');
      expect(c.state.themeMode, ThemeMode.dark);
    });

    test('applyFromAccount ignora idioma no soportado y valores nulos',
        () async {
      final c = await _cubit({'pref_locale': 'en'});
      await c.applyFromAccount(language: 'de');
      await c.applyFromAccount();
      expect(c.state.locale.languageCode, 'en');
    });
  });
}

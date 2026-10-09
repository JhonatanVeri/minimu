// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Cerrar';

  @override
  String get commonLoading => 'Cargando…';

  @override
  String get commonRetry => 'Reintentar';

  @override
  String get prefsOpen => 'Idioma y tema';

  @override
  String get prefsLanguage => 'Idioma';

  @override
  String get prefsTheme => 'Tema';

  @override
  String get prefsThemeLight => 'Claro';

  @override
  String get prefsThemeDark => 'Oscuro';

  @override
  String get prefsThemeSystem => 'Sistema';

  @override
  String get prefsSaveError =>
      'No se pudo guardar tu preferencia. Se aplicó solo en este dispositivo.';
}

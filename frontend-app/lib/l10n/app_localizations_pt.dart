// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonLoading => 'Carregando…';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get prefsOpen => 'Idioma e tema';

  @override
  String get prefsLanguage => 'Idioma';

  @override
  String get prefsTheme => 'Tema';

  @override
  String get prefsThemeLight => 'Claro';

  @override
  String get prefsThemeDark => 'Escuro';

  @override
  String get prefsThemeSystem => 'Sistema';

  @override
  String get prefsSaveError =>
      'Não foi possível salvar sua preferência. Ela foi aplicada somente neste dispositivo.';
}

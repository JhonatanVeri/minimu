// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonLoading => 'Chargement…';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get prefsOpen => 'Langue et thème';

  @override
  String get prefsLanguage => 'Langue';

  @override
  String get prefsTheme => 'Thème';

  @override
  String get prefsThemeLight => 'Clair';

  @override
  String get prefsThemeDark => 'Sombre';

  @override
  String get prefsThemeSystem => 'Système';

  @override
  String get prefsSaveError =>
      'Votre préférence n\'a pas pu être enregistrée. Elle n\'a été appliquée que sur cet appareil.';
}

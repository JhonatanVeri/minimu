// =============================================================================
// Archivo      : lib/shared/widgets/preferences_button.dart
// Descripción  : Botón que abre un selector de idioma (es/en/fr/pt) y tema
//                (claro/oscuro/sistema). Aplica el cambio al instante y, si hay
//                sesión, lo guarda en la cuenta del usuario.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/preferences/preferences_cubit.dart';
import '../../features/auth/domain/auth_cubit.dart';
import '../../l10n/app_localizations.dart';

const languageNames = {
  'es': 'Español',
  'en': 'English',
  'fr': 'Français',
  'pt': 'Português',
};

class PreferencesButton extends StatelessWidget {
  final Color? color;
  const PreferencesButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      icon: Icon(Icons.translate, size: 20, color: color),
      tooltip: l10n.prefsOpen,
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<PreferencesCubit>()),
            BlocProvider.value(value: context.read<AuthCubit>()),
          ],
          child: const PreferencesSheet(),
        ),
      ),
    );
  }
}

class PreferencesSheet extends StatelessWidget {
  const PreferencesSheet({super.key});

  Future<void> _afterChange(BuildContext context,
      {String? language, String? theme}) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).prefsSaveError;
    final ok = await context
        .read<AuthCubit>()
        .savePreferences(language: language, theme: theme);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    final themeOptions = {
      ThemeMode.light: (Icons.light_mode, l10n.prefsThemeLight),
      ThemeMode.dark: (Icons.dark_mode, l10n.prefsThemeDark),
      ThemeMode.system: (Icons.brightness_auto, l10n.prefsThemeSystem),
    };

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.prefsLanguage,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in languageNames.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: state.locale.languageCode == entry.key,
                    onSelected: (_) {
                      cubit.setLocale(entry.key);
                      _afterChange(context, language: entry.key);
                    },
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l10n.prefsTheme,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in themeOptions.entries)
                  ChoiceChip(
                    avatar: Icon(entry.value.$1, size: 16),
                    label: Text(entry.value.$2),
                    selected: state.themeMode == entry.key,
                    onSelected: (_) {
                      cubit.setThemeMode(entry.key);
                      _afterChange(context,
                          theme: themeModeToString(entry.key));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

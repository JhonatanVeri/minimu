// =============================================================================
// Archivo      : lib/main.dart
// Descripción  : Punto de entrada de la aplicación MINIMU. Inicializa el splash
//                nativo, la localización (es/en/fr/pt), el tema y el AuthCubit global.
//                Escucha el estado del cubit para retirar el splash al terminar
//                la restauración de sesión.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, flutter_native_splash, intl, app_router,
//                app_theme, auth_cubit, auth_repository
// =============================================================================

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/network/dio_client.dart';
import 'core/preferences/preferences_cubit.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/domain/auth_cubit.dart';
import 'l10n/app_localizations.dart';

void main() async {
  // Una versión publicada sin la URL del API apuntaría al propio equipo del usuario
  if (kReleaseMode && !const bool.hasEnvironment('API_BASE_URL')) {
    throw StateError('Compila con --dart-define=API_BASE_URL=https://.../api');
  }
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await initializeDateFormatting();
  final authCubit = AuthCubit(AuthRepository());
  onSessionExpired = authCubit.sessionExpired;
  final prefsCubit = await PreferencesCubit.load();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authCubit),
        BlocProvider.value(value: prefsCubit),
      ],
      child: MinimumApp(authCubit: authCubit),
    ),
  );
}

class MinimumApp extends StatefulWidget {
  final AuthCubit authCubit;
  const MinimumApp({super.key, required this.authCubit});

  @override
  State<MinimumApp> createState() => _MinimumAppState();
}

class _MinimumAppState extends State<MinimumApp> {
  late final _router = buildRouter(widget.authCubit);

  @override
  void initState() {
    super.initState();
    // El estado inicial puede haberse emitido antes de suscribirnos (el main
    // espera las preferencias): se revisa el estado actual y luego el stream.
    void maybeRemoveSplash(AuthState s) {
      if (s is! AuthInitial && s is! AuthLoading) {
        FlutterNativeSplash.remove();
      }
    }

    maybeRemoveSplash(widget.authCubit.state);
    widget.authCubit.stream.listen(maybeRemoveSplash, cancelOnError: false);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    // Al iniciar sesión (no al restaurar la sesión) se aplican idioma y tema
    // guardados en la cuenta.
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, next) =>
          next is AuthAuthenticated &&
          (prev is AuthLoading || prev is AuthAwaitingOtp),
      listener: (context, state) {
        final user = (state as AuthAuthenticated).user;
        context
            .read<PreferencesCubit>()
            .applyFromAccount(language: user.language, theme: user.theme);
      },
      child: MaterialApp.router(
        title: 'MINIMU',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: prefs.themeMode,
        locale: prefs.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

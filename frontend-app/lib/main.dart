// =============================================================================
// Archivo      : lib/main.dart
// Descripción  : Punto de entrada de la aplicación MINIMU. Inicializa el splash
//                nativo, la localización en español y el AuthCubit global.
//                Escucha el estado del cubit para retirar el splash al terminar
//                la restauración de sesión.
// Autor        : Jhonatan Vera
// Creado       : 2026-05-25
// Modificado   : 2026-05-25
// Dependencias : flutter_bloc, flutter_native_splash, intl, app_router,
//                app_theme, auth_cubit, auth_repository
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/domain/auth_cubit.dart';

void main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  await initializeDateFormatting('es_ES');
  final authCubit = AuthCubit(AuthRepository());
  runApp(
    BlocProvider.value(
      value: authCubit,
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
    widget.authCubit.stream.listen((s) {
      if (s is! AuthInitial && s is! AuthLoading) {
        FlutterNativeSplash.remove();
      }
    }, cancelOnError: false);
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'MINIMU',
        theme: AppTheme.light,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      );
}

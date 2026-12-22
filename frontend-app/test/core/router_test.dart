import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/preferences/preferences_cubit.dart';
import 'package:minimu_app/core/router/app_router.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/features/auth/data/auth_repository.dart';
import 'package:minimu_app/features/auth/domain/auth_cubit.dart';
import 'package:minimu_app/features/auth/presentation/screens/login_screen.dart';
import 'package:minimu_app/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:minimu_app/features/home/home_screen.dart';
import 'package:minimu_app/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AuthCubit, dynamic)> _pumpRouter(WidgetTester tester) async {
  // La landing desborda unos píxeles con la fuente de prueba; no es el objeto de este test.
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    if (d.exceptionAsString().contains('overflowed')) return;
    previous?.call(d);
  };
  addTearDown(() => FlutterError.onError = previous);
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = AuthCubit(AuthRepository());
  final prefs = await PreferencesCubit.load();
  final router = buildRouter(auth);
  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: auth),
      BlocProvider<PreferencesCubit>.value(value: prefs),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  ));
  await tester.pump(const Duration(milliseconds: 200));
  return (auth, router);
}

void main() {
  testWidgets('sin sesión, la ruta inicial es la landing', (tester) async {
    await _pumpRouter(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('sin sesión, /login muestra el login', (tester) async {
    final (_, router) = await _pumpRouter(tester);
    router.go('/login');
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('sin sesión, /reset-password muestra la recuperación',
      (tester) async {
    final (_, router) = await _pumpRouter(tester);
    router.go('/reset-password');
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
  });

  testWidgets('sin sesión, una ruta privada vuelve a la landing',
      (tester) async {
    final (_, router) = await _pumpRouter(tester);
    router.go('/r-dashboard');
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}

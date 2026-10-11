import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/preferences/preferences_cubit.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/features/auth/data/auth_repository.dart';
import 'package:minimu_app/features/auth/domain/auth_cubit.dart';
import 'package:minimu_app/features/auth/presentation/screens/login_screen.dart';
import 'package:minimu_app/features/auth/presentation/widgets/auth_kit.dart';
import 'package:minimu_app/l10n/app_localizations.dart';
import 'package:minimu_app/shared/widgets/glass/glass.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repositorio simulado: cada login lanza el siguiente error de la cola.
class _FakeRepo extends AuthRepository {
  final List<AuthException> errors;
  int calls = 0;
  _FakeRepo(this.errors);

  @override
  Future<Object> login(String email, String password) async {
    final e = errors[calls.clamp(0, errors.length - 1)];
    calls++;
    throw e;
  }
}

Widget _app(Widget child,
    {AuthCubit? cubit, PreferencesCubit? prefs, Locale locale = const Locale('es')}) {
  final app = MaterialApp(
    theme: AppTheme.light,
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
  final providers = <BlocProvider>[
    if (cubit != null) BlocProvider<AuthCubit>.value(value: cubit),
    if (prefs != null) BlocProvider<PreferencesCubit>.value(value: prefs),
  ];
  return providers.isEmpty ? app : MultiBlocProvider(providers: providers, child: app);
}

void _bigScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  group('OtpField', () {
    Widget host(ValueNotifier<String> v, List<String> done,
        {bool invalid = false, bool enabled = true}) =>
        _app(Scaffold(
          body: Center(
            child: ValueListenableBuilder<String>(
              valueListenable: v,
              builder: (_, value, _) => OtpField(
                value: value,
                invalid: invalid,
                enabled: enabled,
                semanticLabel: 'Código',
                onChanged: (x) => v.value = x,
                onCompleted: done.add,
              ),
            ),
          ),
        ));

    testWidgets('escribir dígitos los muestra en las casillas', (tester) async {
      final v = ValueNotifier('');
      await tester.pumpWidget(host(v, []));
      await tester.enterText(find.byType(TextField), '123');
      await tester.pump();
      expect(v.value, '123');
      for (final d in ['1', '2', '3']) {
        expect(find.text(d), findsOneWidget);
      }
    });

    testWidgets('completa una sola vez al llegar a 6 dígitos', (tester) async {
      final v = ValueNotifier('');
      final done = <String>[];
      await tester.pumpWidget(host(v, done));
      await tester.enterText(find.byType(TextField), '12345');
      await tester.pump();
      expect(done, isEmpty);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      expect(done, ['123456']);
    });

    testWidgets('pegar con espacios y letras deja solo los dígitos',
        (tester) async {
      final v = ValueNotifier('');
      final done = <String>[];
      await tester.pumpWidget(host(v, done));
      await tester.enterText(find.byType(TextField), '654 321');
      await tester.pump();
      expect(v.value, '654321');
      expect(done, ['654321']);
    });

    testWidgets('un código más largo se recorta a 6', (tester) async {
      final v = ValueNotifier('');
      await tester.pumpWidget(host(v, []));
      await tester.enterText(find.byType(TextField), '12345678');
      await tester.pump();
      expect(v.value.length, lessThanOrEqualTo(6));
    });

    testWidgets('deshabilitado no acepta texto', (tester) async {
      final v = ValueNotifier('');
      await tester.pumpWidget(host(v, [], enabled: false));
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });

    testWidgets('se puede limpiar desde fuera (tras un error)', (tester) async {
      final v = ValueNotifier('');
      await tester.pumpWidget(host(v, []));
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      v.value = '';
      await tester.pump();
      expect(find.text('1'), findsNothing);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, '');
    });

    testWidgets('tras limpiar, completar de nuevo vuelve a disparar',
        (tester) async {
      final v = ValueNotifier('');
      final done = <String>[];
      await tester.pumpWidget(host(v, done));
      await tester.enterText(find.byType(TextField), '111111');
      await tester.pump();
      v.value = '';
      await tester.pump();
      await tester.enterText(find.byType(TextField), '111111');
      await tester.pump();
      expect(done, ['111111', '111111']);
    });
  });

  group('CountdownController', () {
    test('cuenta hacia atrás y se detiene en 0', () async {
      final c = CountdownController();
      c.start(2);
      expect(c.remaining, 2);
      await Future<void>.delayed(const Duration(milliseconds: 2300));
      expect(c.remaining, 0);
      expect(c.done, isTrue);
      c.dispose();
    });

    test('start(0) termina de inmediato', () {
      final c = CountdownController()..start(0);
      expect(c.done, isTrue);
      c.dispose();
    });
  });

  group('LoginScreen', () {
    Future<void> pumpLogin(WidgetTester tester, _FakeRepo repo,
        {Locale locale = const Locale('es')}) async {
      _bigScreen(tester);
      SharedPreferences.setMockInitialValues({});
      final prefs = await PreferencesCubit.load();
      await tester.pumpWidget(_app(const LoginScreen(),
          cubit: AuthCubit(repo), prefs: prefs, locale: locale));
      await tester.pump(const Duration(milliseconds: 50));
    }

    Future<void> submit(WidgetTester tester) async {
      await tester.tap(find.text('Ingresar').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('campos vacíos muestran errores en línea y no llaman al API',
        (tester) async {
      final repo = _FakeRepo([const AuthException('x')]);
      await pumpLogin(tester, repo);
      await submit(tester);
      expect(find.text('Escribe tu correo electrónico.'), findsOneWidget);
      expect(find.text('Escribe tu contraseña.'), findsOneWidget);
      expect(repo.calls, 0);
    });

    testWidgets('correo inválido se marca y no se envía', (tester) async {
      final repo = _FakeRepo([const AuthException('x')]);
      await pumpLogin(tester, repo);
      await tester.enterText(find.byType(TextFormField).first, 'no-es-correo');
      await tester.enterText(find.byType(TextFormField).last, 'Clave1234');
      await submit(tester);
      expect(find.textContaining('correo válido'), findsOneWidget);
      expect(repo.calls, 0);
    });

    testWidgets('credenciales incorrectas con intentos restantes',
        (tester) async {
      final repo = _FakeRepo([
        const AuthException('x',
            code: 'INVALID_CREDENTIALS', statusCode: 401, attemptsLeft: 2),
      ]);
      await pumpLogin(tester, repo);
      await tester.enterText(find.byType(TextFormField).first, 'ana@colegio.edu.co');
      await tester.enterText(find.byType(TextFormField).last, 'mala');
      await submit(tester);
      expect(find.textContaining('Te quedan 2 intentos'), findsOneWidget);
      expect(repo.calls, 1);
    });

    testWidgets('el quinto intento muestra el aviso de bloqueo de 15 minutos',
        (tester) async {
      final repo = _FakeRepo([
        const AuthException('x',
            code: 'INVALID_CREDENTIALS',
            statusCode: 401,
            attemptsLeft: 0,
            lockoutMinutes: 15),
      ]);
      await pumpLogin(tester, repo);
      await tester.enterText(find.byType(TextFormField).first, 'ana@colegio.edu.co');
      await tester.enterText(find.byType(TextFormField).last, 'mala');
      await submit(tester);
      expect(find.text('Cuenta bloqueada temporalmente'), findsOneWidget);
      expect(find.textContaining('15 minutos'), findsOneWidget);
    });

    testWidgets('cuenta bloqueada: cuenta regresiva y botón deshabilitado',
        (tester) async {
      final repo = _FakeRepo([
        const AuthException('x',
            code: 'ACCOUNT_LOCKED', statusCode: 403, retryAfter: 125),
      ]);
      await pumpLogin(tester, repo);
      await tester.enterText(find.byType(TextFormField).first, 'ana@colegio.edu.co');
      await tester.enterText(find.byType(TextFormField).last, 'Clave1234');
      await submit(tester);
      expect(find.textContaining('02:05'), findsOneWidget);
      // El botón queda deshabilitado mientras dure el bloqueo (opacidad 0.5).
      final submitButton = find.widgetWithText(GlassButton, 'Ingresar');
      final op = tester.widget<Opacity>(
          find.descendant(of: submitButton, matching: find.byType(Opacity)).first);
      expect(op.opacity, 0.5);
      await tester.pumpWidget(const SizedBox()); // desmonta y cancela el timer
    });

    testWidgets('sin red muestra el mensaje de conexión', (tester) async {
      final repo = _FakeRepo([const AuthException('x', isNetwork: true)]);
      await pumpLogin(tester, repo);
      await tester.enterText(find.byType(TextFormField).first, 'ana@colegio.edu.co');
      await tester.enterText(find.byType(TextFormField).last, 'Clave1234');
      await submit(tester);
      expect(find.textContaining('conectar con el servidor'), findsOneWidget);
    });

    testWidgets('los textos cambian con el idioma', (tester) async {
      final repo = _FakeRepo([const AuthException('x')]);
      await pumpLogin(tester, repo, locale: const Locale('en'));
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Sign in'), findsWidgets);
      await pumpLogin(tester, repo, locale: const Locale('fr'));
      expect(find.text('Content de vous revoir'), findsOneWidget);
      await pumpLogin(tester, repo, locale: const Locale('pt'));
      expect(find.text('Bem-vindo de volta'), findsOneWidget);
    });

    testWidgets('conserva la imagen original del login', (tester) async {
      await pumpLogin(tester, _FakeRepo([const AuthException('x')]));
      final images = tester.widgetList<Image>(find.byType(Image)).toList();
      final names = images
          .map((i) => i.image)
          .whereType<AssetImage>()
          .map((a) => a.assetName)
          .toList();
      expect(names, contains('assets/escritorio.png'));
      expect(names, contains('assets/logo.png'));
    });
  });
}

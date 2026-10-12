import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:minimu_app/core/network/dio_client.dart';
import 'package:minimu_app/core/preferences/preferences_cubit.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/features/auth/data/auth_repository.dart';
import 'package:minimu_app/features/auth/domain/auth_cubit.dart';
import 'package:minimu_app/features/auth/domain/institution_model.dart';
import 'package:minimu_app/features/auth/domain/user_model.dart';
import 'package:minimu_app/features/parent/presentation/screens/p_dashboard_screen.dart';
import 'package:minimu_app/features/rector/presentation/screens/r_dashboard_screen.dart';
import 'package:minimu_app/features/student/presentation/screens/e_dashboard_screen.dart';
import 'package:minimu_app/features/superadmin/presentation/screens/sa_dashboard_screen.dart';
import 'package:minimu_app/features/teacher/presentation/screens/t_dashboard_screen.dart';
import 'package:minimu_app/l10n/app_localizations.dart';
import 'package:minimu_app/shared/widgets/dashboard_widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Adaptador HTTP falso: responde según el primer fragmento de ruta que coincida.
class _FakeAdapter implements HttpClientAdapter {
  final Map<String, Object Function()> routes;
  final List<String> calls = [];
  _FakeAdapter(this.routes);

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream,
      Future<void>? cancelFuture) async {
    calls.add(options.uri.path);
    final key = (routes.keys.toList()..sort((a, b) => b.length.compareTo(a.length)))
        .where((k) => options.uri.path.contains(k))
        .firstOrNull;
    if (key == null) return ResponseBody.fromString('[]', 200, headers: _json);
    final v = routes[key]!();
    if (v is int) return ResponseBody.fromString('{}', v, headers: _json);
    return ResponseBody.fromString(jsonEncode(v), 200, headers: _json);
  }

  static const _json = {
    Headers.contentTypeHeader: [Headers.jsonContentType]
  };

  @override
  void close({bool force = false}) {}
}

class _Auth extends AuthCubit {
  _Auth() : super(AuthRepository());
  void signIn(UserRole role, {String name = 'Rosa Rectora'}) => emit(AuthAuthenticated(
        user: UserModel(id: 'u1', name: name, email: 'x@y.co', role: role),
        institution: const InstitutionModel(
            id: 'i1',
            name: 'Colegio San José',
            primaryColor: '#2E5E1E',
            secondaryColor: '#C9A84C',
            gradingMin: 0,
            gradingMax: 5,
            periodMode: 'SEMESTER',
            status: 'ACTIVE'),
      ));
}

Future<_Auth> _pump(
  WidgetTester tester,
  Widget screen,
  UserRole role, {
  Locale locale = const Locale('es'),
  Size size = const Size(1000, 1400),
  String name = 'Rosa Rectora',
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = _Auth();
  final prefs = await PreferencesCubit.load();
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  auth.signIn(role, name: name);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: screen)),
    GoRoute(path: '/r/staff', builder: (_, _) => const Text('ruta:/r/staff')),
    GoRoute(path: '/r/estudiantes', builder: (_, _) => const Text('ruta:/r/estudiantes')),
  ]);
  await tester.pumpWidget(MultiBlocProvider(
    providers: [
      BlocProvider<AuthCubit>.value(value: auth),
      BlocProvider<PreferencesCubit>.value(value: prefs),
    ],
    child: MaterialApp.router(
      theme: AppTheme.light,
      locale: locale,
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
  await tester.pump();
  return auth;
}

Future<void> _settle(WidgetTester tester) async {
  // Deja que las respuestas simuladas (fuera del reloj falso) lleguen.
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  late HttpClientAdapter original;
  setUp(() => original = dio.httpClientAdapter);
  tearDown(() => dio.httpClientAdapter = original);

  group('piezas compartidas', () {
    Widget host(Widget child, {Locale locale = const Locale('es')}) => MaterialApp(
          theme: AppTheme.light,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: SingleChildScrollView(child: child)),
        );

    testWidgets('StatCard muestra valor y etiqueta y responde al toque', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(StatCard(
        label: 'Estudiantes',
        value: '142',
        icon: Icons.school,
        color: Colors.green,
        onTap: () => taps++,
      )));
      expect(find.text('142'), findsOneWidget);
      expect(find.text('Estudiantes'), findsOneWidget);
      await tester.tap(find.text('142'));
      expect(taps, 1);
    });

    testWidgets('StatCard expone etiqueta y valor a lectores de pantalla', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(StatCard(
          label: 'Docentes', value: '18', icon: Icons.people, color: Colors.green, onTap: () {})));
      expect(find.bySemanticsLabel('Docentes: 18'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('StatGrid usa 2 columnas en móvil y 4 en pantalla ancha', (tester) async {
      Future<double> widthOfFirst(Size size) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(host(StatGrid(children: [
          for (var i = 0; i < 4; i++) Container(key: ValueKey('c$i'), height: 40),
        ])));
        return tester.getSize(find.byKey(const ValueKey('c0'))).width;
      }

      final narrow = await widthOfFirst(const Size(400, 800));
      final wide = await widthOfFirst(const Size(1200, 800));
      expect(narrow, greaterThan(150)); // ~ mitad de 400
      expect(wide, lessThan(300)); // ~ cuarto de 1200
      expect(wide, lessThan(narrow * 1.6));
    });

    testWidgets('StatGridSkeleton dibuja el número de tarjetas pedido', (tester) async {
      await tester.pumpWidget(host(const StatGridSkeleton(count: 3)));
      expect(find.byType(StatGrid), findsOneWidget);
      expect(tester.widgetList(find.descendant(of: find.byType(StatGrid), matching: find.byType(SizedBox))).length,
          greaterThanOrEqualTo(3));
    });

    testWidgets('DashboardErrorCard muestra el reintento y lo ejecuta', (tester) async {
      var retries = 0;
      await tester.pumpWidget(host(DashboardErrorCard(message: 'Falló todo', onRetry: () => retries++)));
      expect(find.text('Falló todo'), findsOneWidget);
      await tester.tap(find.text('Reintentar'));
      expect(retries, 1);
    });

    testWidgets('DashboardErrorCard sin mensaje usa el texto localizado', (tester) async {
      await tester.pumpWidget(host(const DashboardErrorCard(), locale: const Locale('en')));
      expect(find.text("We couldn't load the data."), findsOneWidget);
      expect(find.text('Retry'), findsNothing); // sin onRetry no hay botón
    });

    testWidgets('WelcomeBanner muestra nombre de pila, institución y rol', (tester) async {
      await tester.pumpWidget(host(const WelcomeBanner(
          userName: 'Rosa María Rectora', institutionName: 'Colegio San José', roleLabel: 'Rector')));
      expect(find.text('Rosa'), findsOneWidget);
      expect(find.text('Colegio San José'), findsOneWidget);
      expect(find.text('RECTOR'), findsOneWidget);
      final greetings = ['Buenos días,', 'Buenas tardes,', 'Buenas noches,'];
      expect(greetings.any((g) => find.text(g).evaluate().isNotEmpty), isTrue);
    });

    testWidgets('QuickTile cumple el tamaño táctil y se activa', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(QuickTile(
          icon: Icons.book,
          label: 'Mis cursos',
          subtitle: 'Ver tus grupos',
          accentColor: Colors.blue,
          onTap: () => taps++)));
      expect(tester.getSize(find.byType(QuickTile)).height, greaterThanOrEqualTo(44));
      await tester.tap(find.text('Mis cursos'));
      expect(taps, 1);
    });
  });

  group('Dashboard del rector', () {
    final data = <String, Object Function()>{
      '/institutions/staff/': () => List.filled(18, {}),
      '/students/': () => List.filled(142, {}),
      '/academic/periods/': () => List.filled(2, {}),
    };

    testWidgets('muestra métricas, accesos rápidos y rol localizado', (tester) async {
      dio.httpClientAdapter = _FakeAdapter(data);
      await _pump(tester, const RDashboardScreen(), UserRole.rector);
      await _settle(tester);
      expect(find.text('142'), findsOneWidget);
      expect(find.text('18'), findsOneWidget);
      expect(find.text('Estudiantes'), findsOneWidget);
      expect(find.text('Docentes'), findsOneWidget);
      expect(find.text('Gestión académica'), findsOneWidget);
      expect(find.text('RECTOR'), findsOneWidget);
    });

    testWidgets('mientras carga muestra esqueletos, no un spinner', (tester) async {
      dio.httpClientAdapter = _FakeAdapter(data);
      await _pump(tester, const RDashboardScreen(), UserRole.rector);
      expect(find.byType(StatGridSkeleton), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      await _settle(tester);
    });

    testWidgets('si el servidor falla ofrece reintentar y se recupera', (tester) async {
      var fail = true;
      dio.httpClientAdapter = _FakeAdapter({
        '/institutions/staff/': () => fail ? 500 : List.filled(3, {}),
        '/students/': () => List.filled(5, {}),
        '/academic/periods/': () => List.filled(1, {}),
      });
      await _pump(tester, const RDashboardScreen(), UserRole.rector);
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Reintentar'));
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsNothing);
      expect(find.text('Docentes'), findsOneWidget);
    });

    testWidgets('los textos siguen el idioma', (tester) async {
      dio.httpClientAdapter = _FakeAdapter(data);
      await _pump(tester, const RDashboardScreen(), UserRole.rector, locale: const Locale('fr'));
      await _settle(tester);
      expect(find.text('Élèves'), findsOneWidget);
      expect(find.text('Actions rapides'), findsOneWidget);
    });

    testWidgets('tocar una métrica navega a su sección', (tester) async {
      dio.httpClientAdapter = _FakeAdapter(data);
      await _pump(tester, const RDashboardScreen(), UserRole.rector);
      await _settle(tester);
      await tester.tap(find.text('Docentes'));
      await tester.pumpAndSettle();
      expect(find.text('ruta:/r/staff'), findsOneWidget);
    });
  });

  group('Dashboard del superadmin', () {
    testWidgets('muestra las tres métricas globales', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({
        '/institutions/': () => List.filled(7, {}),
        '/solicitudes/': () => List.filled(4, {}),
        '/auth/users/': () => List.filled(53, {}),
      });
      await _pump(tester, const SaDashboardScreen(), UserRole.superadmin, name: 'Sofía Superadmin');
      await _settle(tester);
      expect(find.text('7'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('53'), findsOneWidget);
      expect(find.text('SUPER ADMINISTRADOR'), findsOneWidget);
    });

    testWidgets('error con reintento', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/auth/users/': () => 500});
      await _pump(tester, const SaDashboardScreen(), UserRole.superadmin);
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);
    });
  });

  group('Dashboard del docente', () {
    testWidgets('sin cursos muestra ceros', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/academic/courses/': () => []});
      await _pump(tester, const TDashboardScreen(), UserRole.teacher, name: 'Daniel Docente');
      await _settle(tester);
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('DOCENTE'), findsOneWidget);
    });

    testWidgets('un error ya no se oculta en silencio', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/academic/courses/': () => 500});
      await _pump(tester, const TDashboardScreen(), UserRole.teacher);
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsOneWidget);
    });
  });

  group('Dashboard del estudiante', () {
    testWidgets('con error muestra el aviso y reintento', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/grades/': () => 500, '/lms/': () => 500});
      await _pump(tester, const EDashboardScreen(), UserRole.student, name: 'Elena Estudiante');
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsOneWidget);
    });

    testWidgets('sin datos: promedio 0.0 y sin pendientes', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({});
      await _pump(tester, const EDashboardScreen(), UserRole.student, name: 'Elena Estudiante');
      await _settle(tester);
      expect(find.text('0.0'), findsOneWidget);
      expect(find.text('ESTUDIANTE'), findsOneWidget);
    });
  });

  group('Dashboard de padres', () {
    testWidgets('sin hijos vinculados lo explica', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/students/my-children/': () => []});
      await _pump(tester, const PDashboardScreen(), UserRole.parent, name: 'Pablo Padre');
      await _settle(tester);
      expect(find.text('Sin hijos vinculados'), findsOneWidget);
      expect(find.textContaining('Contacta al administrador'), findsOneWidget);
    });

    testWidgets('error con reintento', (tester) async {
      dio.httpClientAdapter = _FakeAdapter({'/students/my-children/': () => 500});
      await _pump(tester, const PDashboardScreen(), UserRole.parent);
      await _settle(tester);
      expect(find.byType(DashboardErrorCard), findsOneWidget);
    });
  });
}

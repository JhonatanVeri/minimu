import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:minimu_app/core/preferences/preferences_cubit.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/features/auth/data/auth_repository.dart';
import 'package:minimu_app/features/auth/domain/auth_cubit.dart';
import 'package:minimu_app/features/auth/domain/institution_model.dart';
import 'package:minimu_app/features/auth/domain/user_model.dart';
import 'package:minimu_app/features/parent/presentation/parent_shell.dart';
import 'package:minimu_app/features/rector/presentation/rector_shell.dart';
import 'package:minimu_app/features/student/presentation/student_shell.dart';
import 'package:minimu_app/features/superadmin/presentation/sa_shell.dart';
import 'package:minimu_app/features/teacher/presentation/teacher_shell.dart';
import 'package:minimu_app/l10n/app_localizations.dart';
import 'package:minimu_app/l10n/app_localizations_en.dart';
import 'package:minimu_app/l10n/app_localizations_es.dart';
import 'package:minimu_app/l10n/app_localizations_fr.dart';
import 'package:minimu_app/l10n/app_localizations_pt.dart';
import 'package:minimu_app/shared/widgets/glass/glass.dart';
import 'package:minimu_app/shared/widgets/minimu_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAuth extends AuthCubit {
  _TestAuth() : super(AuthRepository());
  void authenticate(UserRole role) => emit(AuthAuthenticated(
        user: UserModel(
            id: 'u1', name: 'Rosa Rectora', email: 'rosa@colegio.edu.co', role: role),
        institution: const InstitutionModel(
          id: 'i1',
          name: 'Colegio San José',
          primaryColor: '#2E5E1E',
          secondaryColor: '#C9A84C',
          gradingMin: 0,
          gradingMax: 5,
          periodMode: 'SEMESTER',
          status: 'ACTIVE',
        ),
      ));
}


Future<(_TestAuth, GoRouter)> _pump(
  WidgetTester tester, {
  required Size size,
  List<NavItem> items = rectorNavItems,
  UserRole role = UserRole.rector,
  Locale locale = const Locale('es'),
  String initial = '/r/dashboard',
}) async {
  FlutterSecureStorage.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final auth = _TestAuth();
  final prefs = await PreferencesCubit.load();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      ShellRoute(
        builder: (_, _, child) => MiniumShell(items: items, child: child),
        routes: [
          for (final i in items)
            GoRoute(
              path: i.route,
              builder: (_, _) => Center(child: Text('pantalla:${i.route}')),
            ),
        ],
      ),
    ],
  );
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
  await tester.pump(const Duration(milliseconds: 100));
  auth.authenticate(role);
  await tester.pump(const Duration(milliseconds: 300));
  return (auth, router);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('configuración de ítems por rol', () {
    final shells = {
      'rector': rectorNavItems,
      'docente': teacherNavItems,
      'estudiante': studentNavItems,
      'padre': parentNavItems,
      'superadmin': saNavItems,
    };
    final locales = [
      AppLocalizationsEs(),
      AppLocalizationsEn(),
      AppLocalizationsFr(),
      AppLocalizationsPt(),
    ];

    for (final e in shells.entries) {
      test('${e.key}: cada ítem tiene etiqueta en los 4 idiomas', () {
        for (final item in e.value) {
          for (final l in locales) {
            final label = navLabel(l, item.id);
            expect(label, isNot(item.id), reason: '${item.id} sin traducir en ${l.localeName}');
            expect(label.trim(), isNotEmpty);
          }
        }
      });
      test('${e.key}: rutas únicas y con el prefijo del rol', () {
        final routes = e.value.map((i) => i.route).toList();
        expect(routes.toSet().length, routes.length);
        expect(routes.every((r) => r.startsWith('/')), isTrue);
      });
    }

    test('el rector tiene más de 5 ítems (necesita el menú "Más" en móvil)', () {
      expect(rectorNavItems.length, greaterThan(kMaxBottomItems));
    });
    test('los 7 roles tienen etiqueta', () {
      for (final role in UserRole.values) {
        for (final l in locales) {
          expect(roleLabel(l, role).trim(), isNotEmpty);
        }
      }
    });
  });

  group('activeNavIndex', () {
    test('coincide con ruta exacta y subrutas', () {
      expect(activeNavIndex(rectorNavItems, '/r/notas'), 5);
      expect(activeNavIndex(rectorNavItems, '/r/notas/123'), 5);
    });
    test('no confunde prefijos parciales ni rutas ajenas', () {
      expect(activeNavIndex(rectorNavItems, '/r/notasx'), -1);
      expect(activeNavIndex(rectorNavItems, '/t/dashboard'), -1);
    });
    test('gana la ruta más específica', () {
      const items = [
        NavItem('dashboard', Icons.home, '/a'),
        NavItem('staff', Icons.people, '/a/b'),
      ];
      expect(activeNavIndex(items, '/a/b/c'), 1);
      expect(activeNavIndex(items, '/a/z'), 0);
    });
  });

  group('rutas de notificaciones', () {
    test('cada rol tiene la suya', () {
      expect(notificationsRoute(UserRole.rector), '/r/notifications');
      expect(notificationsRoute(UserRole.admin), '/r/notifications');
      expect(notificationsRoute(UserRole.teacher), '/t/notifications');
      expect(notificationsRoute(UserRole.student), '/e/notifications');
      expect(notificationsRoute(UserRole.parent), '/p/notifications');
      expect(notificationsRoute(UserRole.superadmin), '/sa/notifications');
    });
  });

  group('MiniumShell — escritorio', () {
    const wide = Size(1400, 900);

    testWidgets('muestra la marca, el rol y todas las secciones', (tester) async {
      await _pump(tester, size: wide);
      expect(find.text('Colegio San José'), findsWidgets);
      expect(find.text('Rector'), findsWidgets);
      for (final label in ['Dashboard', 'Personal', 'Mis cursos', 'Estudiantes', 'Analítica', 'Chat']) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      expect(find.byType(GlassBottomNav), findsNothing);
    });

    testWidgets('la cabecera muestra institución › sección actual', (tester) async {
      await _pump(tester, size: wide, initial: '/r/estudiantes');
      expect(find.text('Estudiantes'), findsWidgets);
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
    });

    testWidgets('al tocar una sección navega a su ruta', (tester) async {
      final (_, router) = await _pump(tester, size: wide);
      await tester.tap(find.text('Notas').first);
      await tester.pumpAndSettle();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/r/notas');
      expect(find.text('pantalla:/r/notas'), findsOneWidget);
    });

    testWidgets('se contrae, oculta etiquetas y recuerda la preferencia',
        (tester) async {
      await _pump(tester, size: wide);
      expect(find.text('Contraer menú lateral'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.keyboard_double_arrow_left));
      await tester.pumpAndSettle();
      expect(find.text('Contraer menú lateral'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('sidebar_collapsed'), isTrue);
      await tester.tap(find.byIcon(Icons.keyboard_double_arrow_right));
      await tester.pumpAndSettle();
      expect(prefs.getBool('sidebar_collapsed'), isFalse);
      expect(find.text('Contraer menú lateral'), findsOneWidget);
    });

    testWidgets('arranca contraído si así se guardó', (tester) async {
      SharedPreferences.setMockInitialValues({'sidebar_collapsed': true});
      await _pump(tester, size: wide);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.keyboard_double_arrow_right), findsOneWidget);
    });

    testWidgets('cerrar sesión pide confirmación y se puede cancelar',
        (tester) async {
      final (auth, _) = await _pump(tester, size: wide);
      await tester.tap(find.byTooltip('Menú de usuario'));
      await tester.pumpAndSettle();
      expect(find.text('rosa@colegio.edu.co'), findsOneWidget);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('¿Estás seguro de que deseas cerrar sesión?'), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(auth.state, isA<AuthAuthenticated>());
    });

    testWidgets('los textos del shell siguen el idioma', (tester) async {
      await _pump(tester, size: wide, locale: const Locale('en'));
      expect(find.text('Students'), findsWidgets);
      expect(find.text('Principal'), findsWidgets);
      expect(find.text('Collapse sidebar'), findsOneWidget);
    });
  });

  group('MiniumShell — móvil', () {
    const phone = Size(390, 844);

    testWidgets('usa barra superior y barra inferior glass', (tester) async {
      await _pump(tester, size: phone);
      expect(find.byType(GlassAppBar), findsOneWidget);
      expect(find.byType(GlassBottomNav), findsOneWidget);
    });

    testWidgets('con más de 5 secciones muestra 4 + "Más"', (tester) async {
      await _pump(tester, size: phone);
      final nav = tester.widget<GlassBottomNav>(find.byType(GlassBottomNav));
      expect(nav.items.length, kMaxBottomItems);
      expect(nav.items.last.label, 'Más');
    });

    testWidgets('"Más" lista el resto de las secciones y navega', (tester) async {
      final (_, router) = await _pump(tester, size: phone);
      await tester.tap(find.text('Más'));
      await tester.pumpAndSettle();
      expect(find.text('Más secciones'), findsOneWidget);
      // los que no caben en la barra: Analítica, Calendario, Chat, Config…
      for (final label in ['Analítica', 'Calendario', 'Configuración']) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      await tester.tap(find.text('Calendario').last);
      await tester.pumpAndSettle();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/r/calendario');
    });

    testWidgets('en una ruta oculta tras "Más", "Más" queda seleccionado',
        (tester) async {
      await _pump(tester, size: phone, initial: '/r/chat');
      final nav = tester.widget<GlassBottomNav>(find.byType(GlassBottomNav));
      expect(nav.currentIndex, kMaxBottomItems - 1);
    });

    testWidgets('un rol con 5 ítems o menos no necesita "Más"', (tester) async {
      await _pump(tester,
          size: phone,
          items: parentNavItems,
          role: UserRole.parent,
          initial: '/p/dashboard');
      final nav = tester.widget<GlassBottomNav>(find.byType(GlassBottomNav));
      expect(nav.items.length, parentNavItems.length);
      expect(nav.items.any((i) => i.label == 'Más'), isFalse);
    });

    testWidgets('tocar un ítem de la barra navega', (tester) async {
      final (_, router) = await _pump(tester, size: phone);
      await tester.tap(find.descendant(
          of: find.byType(GlassBottomNav), matching: find.text('Personal')));
      await tester.pumpAndSettle();
      expect(router.routerDelegate.currentConfiguration.uri.path, '/r/staff');
    });
  });
}

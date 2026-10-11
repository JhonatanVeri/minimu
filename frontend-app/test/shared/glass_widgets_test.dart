import 'dart:ui' show Tristate;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimu_app/core/theme/app_theme.dart';
import 'package:minimu_app/core/theme/app_tokens.dart';
import 'package:minimu_app/shared/widgets/glass/glass.dart';

Widget host(Widget child,
        {ThemeData? theme, bool highContrast = false, Size? size}) =>
    MaterialApp(
      theme: theme ?? AppTheme.light,
      home: MediaQuery(
        data: MediaQueryData(
          highContrast: highContrast,
          size: size ?? const Size(400, 800),
        ),
        child: Scaffold(body: Center(child: child)),
      ),
    );

void main() {
  group('GlassSurface / GlassCard', () {
    testWidgets('con blur usa BackdropFilter dentro de ClipRRect',
        (tester) async {
      await tester.pumpWidget(host(const GlassCard(child: Text('hola'))));
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(
        find.descendant(
            of: find.byType(ClipRRect), matching: find.byType(BackdropFilter)),
        findsOneWidget,
      );
      expect(find.text('hola'), findsOneWidget);
    });

    testWidgets('blur:false no usa BackdropFilter (ítems de lista)',
        (tester) async {
      await tester.pumpWidget(
          host(const GlassCard(blur: false, child: Text('item'))));
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('alto contraste: superficie sólida sin blur', (tester) async {
      await tester.pumpWidget(
          host(const GlassCard(child: Text('x')), highContrast: true));
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('onTap se dispara', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
          host(GlassCard(onTap: () => taps++, child: const Text('tap'))));
      await tester.tap(find.text('tap'));
      expect(taps, 1);
    });

    testWidgets('funciona en tema oscuro', (tester) async {
      await tester.pumpWidget(
          host(const GlassCard(child: Text('dark')), theme: AppTheme.dark));
      expect(find.text('dark'), findsOneWidget);
    });
  });

  testWidgets('GlassBackground pinta base y 4 destellos', (tester) async {
    await tester.pumpWidget(
        host(const SizedBox.expand(child: GlassBackground(child: Text('bg')))));
    expect(find.byType(DecoratedBox), findsAtLeastNWidgets(4));
    expect(find.text('bg'), findsOneWidget);
  });

  group('GlassButton', () {
    testWidgets('dispara onPressed y mide al menos 44 px', (tester) async {
      var n = 0;
      await tester.pumpWidget(
          host(GlassButton(label: 'Entrar', onPressed: () => n++)));
      await tester.tap(find.text('Entrar'));
      expect(n, 1);
      expect(tester.getSize(find.byType(GlassButton)).height,
          greaterThanOrEqualTo(kMinTouchTarget));
    });

    testWidgets('loading deshabilita y muestra progreso', (tester) async {
      var n = 0;
      await tester.pumpWidget(host(
          GlassButton(label: 'Entrar', loading: true, onPressed: () => n++)));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Entrar'), warnIfMissed: false);
      expect(n, 0);
    });

    testWidgets('sin onPressed queda deshabilitado', (tester) async {
      await tester.pumpWidget(
          host(const GlassButton(label: 'No', onPressed: null)));
      final op = tester.widget<Opacity>(find.byType(Opacity).first);
      expect(op.opacity, 0.5);
    });

    testWidgets('todas las variantes se construyen', (tester) async {
      for (final v in GlassButtonVariant.values) {
        await tester.pumpWidget(host(
            GlassButton(label: 'v', onPressed: () {}, variant: v, icon: Icons.add)));
        expect(find.text('v'), findsOneWidget);
      }
    });
  });

  group('GlassTextField', () {
    testWidgets('escribe texto y muestra error', (tester) async {
      final c = TextEditingController();
      await tester.pumpWidget(host(
          GlassTextField(controller: c, label: 'Correo', errorText: 'Inválido')));
      await tester.enterText(find.byType(TextFormField), 'a@b.co');
      expect(c.text, 'a@b.co');
      expect(find.text('Inválido'), findsOneWidget);
    });

    testWidgets('mostrar/ocultar contraseña', (tester) async {
      await tester.pumpWidget(host(const GlassTextField(
          label: 'Clave', obscure: true, toggleObscureLabel: 'Mostrar')));
      EditableText field() => tester.widget<EditableText>(find.byType(EditableText));
      expect(field().obscureText, isTrue);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(field().obscureText, isFalse);
    });
  });

  group('GlassBottomNav', () {
    const items = [
      GlassNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Inicio'),
      GlassNavItem(icon: Icons.grade_outlined, label: 'Notas'),
      GlassNavItem(icon: Icons.chat_bubble_outline, label: 'Chat'),
    ];

    testWidgets('notifica el índice tocado y marca el seleccionado',
        (tester) async {
      var idx = -1;
      await tester.pumpWidget(host(GlassBottomNav(
          items: items, currentIndex: 0, onTap: (i) => idx = i)));
      await tester.tap(find.text('Notas'));
      expect(idx, 1);
      expect(find.byIcon(Icons.home), findsOneWidget); // activeIcon
    });

    testWidgets('cada ítem cumple el tamaño táctil', (tester) async {
      await tester.pumpWidget(host(GlassBottomNav(
          items: items, currentIndex: 1, onTap: (_) {})));
      for (final label in ['Inicio', 'Notas', 'Chat']) {
        final box = tester.getSize(find.ancestor(
            of: find.text(label), matching: find.byType(ConstrainedBox)).first);
        expect(box.height, greaterThanOrEqualTo(kMinTouchTarget));
      }
    });

    testWidgets('dentro de un Scaffold mide lo que su contenido, no la pantalla',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: const SizedBox.expand(),
          bottomNavigationBar:
              GlassBottomNav(items: items, currentIndex: 0, onTap: (_) {}),
        ),
      ));
      final rect = tester.getRect(find.byType(GlassBottomNav));
      expect(rect.height, lessThan(120));
      expect(rect.bottom, 844);
    });

    testWidgets('semántica: selected', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(GlassBottomNav(
          items: items, currentIndex: 2, onTap: (_) {})));
      expect(tester.getSemantics(find.text('Chat')).flagsCollection.isSelected,
          Tristate.isTrue);
      handle.dispose();
    });
  });

  testWidgets('GlassAppBar muestra el título y las acciones', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        appBar: GlassAppBar(
          title: const Text('Panel'),
          actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.search))],
        ),
      ),
    ));
    expect(find.text('Panel'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('showGlassDialog muestra título, contenido y acciones',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => showGlassDialog<void>(
              context: ctx,
              title: 'Eliminar',
              content: const Text('¿Seguro?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
              ],
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar'), findsOneWidget);
    expect(find.text('¿Seguro?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('¿Seguro?'), findsNothing);
  });

  testWidgets('showGlassBottomSheet construye el contenido', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () => showGlassBottomSheet<void>(
                context: ctx, builder: (_) => const Text('hoja')),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('hoja'), findsOneWidget);
  });
}

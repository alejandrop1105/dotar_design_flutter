import 'package:dotar_design_example/main.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The menu's background loops forever, so the tests step the clock instead
/// of settling: animations need several frames, not one long pump.
Future<void> step(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1360, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PreviewApp());
}

Future<void> openPage(WidgetTester tester, String label) async {
  await tester.tap(find.byTooltip('Menú'));
  await step(tester);
  await tester.tap(find.text(label).last);
  await step(tester);
}

ThemeData themeOf(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  final dark = app.themeMode == ThemeMode.dark;
  return dark ? app.darkTheme! : app.theme!;
}

void main() {
  testWidgets('starts on the tokens, with the default brand', (tester) async {
    await pumpApp(tester);
    expect(find.text('brandDefault'), findsOneWidget);
    expect(find.text('#18549C'), findsWidgets);
    expect(themeOf(tester).colorScheme.primary, DotarColors.brandDefault);
  });

  testWidgets('every color swatch is drawn full width, translucent or not', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final color in [DotarColors.brandDefault, DotarColors.onDarkHigh]) {
      final swatch = find.byWidgetPredicate(
        (w) => w is ColoredBox && w.color == color,
      );
      expect(tester.getSize(swatch.first).width, greaterThan(100));
    }
  });

  testWidgets('the menu opens the themes page with both themes', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPage(tester, 'Temas');
    expect(find.text('Claro'), findsOneWidget);
    expect(find.text('Oscuro'), findsOneWidget);
    expect(find.text('Guardar'), findsNWidgets(2));
  });

  testWidgets('the menu page lists the shell\'s token defaults', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPage(tester, 'Menú');
    expect(find.text('Abrir el menú'), findsOneWidget);
    expect(
      find.text('${DotarShell.slide.toStringAsFixed(0)} px'),
      findsOneWidget,
    );
  });

  testWidgets('a brand chosen in the picker is the primary color', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Marca'));
    await step(tester);
    await tester.tap(find.text('Naranja DEAM').last);
    await step(tester);
    expect(themeOf(tester).colorScheme.primary, const Color(0xFFF06D42));
  });

  testWidgets('the mode button switches to the dark theme and back', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byTooltip('Modo oscuro'));
    await step(tester);
    expect(themeOf(tester).brightness, Brightness.dark);
    await tester.tap(find.byTooltip('Modo claro'));
    await step(tester);
    expect(themeOf(tester).brightness, Brightness.light);
  });

  testWidgets('the bottom bar page shows both layouts, live', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Barra inferior');
    final bars = tester
        .widgetList<DotarBottomBar>(find.byType(DotarBottomBar))
        .toList();
    expect(bars.map((b) => b.style), [
      DotarBottomBarStyle.curved,
      DotarBottomBarStyle.pill,
    ]);
    expect(
      find.descendant(
        of: find.byType(DotarBottomBar).first,
        matching: find.text('MESAS'),
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Nueva carga'), findsOneWidget);

    await tester.tap(find.byTooltip('Historial'));
    await step(tester);
    final pill = tester
        .widgetList<DotarBottomBar>(find.byType(DotarBottomBar))
        .last;
    expect(pill.currentIndex, 1);
  });

  testWidgets('the numbers page counts to each new total', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Números');
    expect(find.byType(DotarAnimatedNumber), findsNWidgets(2));
    expect(find.text(r'$ 1250.00'), findsNWidgets(2));
    await tester.tap(find.text('Agregar \$ 3500'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(r'$ 4750.00'), findsNothing);
    await step(tester);
    expect(find.text(r'$ 4750.00'), findsNWidgets(2));
  });
}

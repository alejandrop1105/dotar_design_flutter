import 'dart:io';

import 'package:dotar_menu/dotar_menu.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The menu draws with the design tokens, not values of its own.
void main() {
  test('the menu\'s sources hardcode no color and no duration', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in sources) {
      final code = file.readAsStringSync();
      expect(code, isNot(contains('Color(0x')), reason: file.path);
      expect(code, isNot(matches(RegExp(r'Duration\('))), reason: file.path);
    }
  });

  test('the shell\'s defaults are the tokens', () {
    final shell = DotarMenuShell(
      controller: DotarMenuController(),
      menu: const SizedBox(),
      child: const SizedBox(),
    );
    expect(shell.duration, DotarMotion.menuToggle);
    expect(shell.curve, DotarMotion.menuToggleCurve);
    expect(shell.slide, DotarShell.slide);
    expect(shell.lift, DotarShell.lift);
    expect(shell.scale, DotarShell.scale);
    expect(shell.rotation, DotarShell.rotation);
    expect(shell.borderRadius, DotarRadii.shell);
    expect(shell.backgroundColor, DotarColors.surfaceDeep);
  });

  testWidgets('the menu draws with the token colors, sizes and radii', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DotarMenu(
            user: const DotarMenuUser(name: 'Juan Pérez', subtitle: 'Mozo'),
            onLogout: () {},
            items: [
              DotarMenuItem(
                icon: Icons.home,
                label: 'Inicio',
                onTap: () {},
                selected: true,
              ),
            ],
            version: '1.0.0',
          ),
        ),
      ),
    );

    TextStyle styleOf(String text) =>
        tester.widget<Text>(find.text(text)).style!;

    expect(styleOf('Juan Pérez').color, DotarColors.onDark);
    expect(styleOf('Juan Pérez').fontSize, DotarTypography.title);
    expect(styleOf('Mozo').color, DotarColors.onDarkHigh);
    expect(
      styleOf('Cerrar Sesión').color,
      DotarColors.danger.withValues(alpha: DotarOpacity.danger),
    );
    expect(styleOf('Inicio').fontSize, DotarTypography.body);
    expect(styleOf('por Dotar Soluciones SAS').color, DotarColors.onDarkSubtle);
    expect(styleOf('v1.0.0').color, DotarColors.onDarkFaint);
    expect(styleOf('v1.0.0').fontSize, DotarTypography.micro);

    final selected = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .singleWhere((d) => d.borderRadius != null);
    expect(selected.borderRadius, BorderRadius.circular(DotarRadii.selection));

    final gradient = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .whereType<LinearGradient>()
        .single;
    expect(gradient.colors, [
      DotarColors.surfaceDeep,
      DotarColors.gradientWarm,
      DotarColors.surfaceDeep,
      DotarColors.gradientCool,
    ]);
  });
}

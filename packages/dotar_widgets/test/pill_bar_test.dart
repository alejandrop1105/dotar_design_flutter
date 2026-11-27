import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const brand = Color(0xFF4F46E5);

const tabs = [
  DotarBottomBarItem(icon: Icons.home_outlined, label: 'Inicio'),
  DotarBottomBarItem(icon: Icons.schedule_rounded, label: 'Historial'),
  DotarBottomBarItem(icon: Icons.cloud_upload_outlined, label: 'Cola'),
  DotarBottomBarItem(icon: Icons.tune_rounded, label: 'Ajustes'),
];

final theme = DotarTheme.light(brand: brand);

Widget app({
  int index = 0,
  ValueChanged<int>? onTap,
  DotarBottomBarAction? action,
}) => MaterialApp(
  theme: theme,
  home: Scaffold(
    bottomNavigationBar: DotarBottomBar(
      style: DotarBottomBarStyle.pill,
      items: tabs,
      currentIndex: index,
      onTap: onTap ?? (_) {},
      action: action,
    ),
  ),
);

DotarBottomBarAction upload(VoidCallback onPressed) => DotarBottomBarAction(
  icon: Icons.add_rounded,
  label: 'Nueva carga',
  onPressed: onPressed,
);

/// The circle behind a tab's or the action's icon (its IconButton has a
/// Material of its own, closer to the icon).
Material circleOf(WidgetTester tester, IconData icon) => tester.widget(
  find.ancestor(
    of: find.byIcon(icon),
    matching: find.byWidgetPredicate(
      (w) => w is Material && w.shape is CircleBorder,
    ),
  ),
);

void main() {
  testWidgets('each tab is an icon with its label as tooltip', (tester) async {
    await tester.pumpWidget(app());
    for (final tab in tabs) {
      expect(find.byIcon(tab.icon), findsOneWidget);
      expect(find.byTooltip(tab.label), findsOneWidget);
    }
  });

  testWidgets('tapping a tab reports its index', (tester) async {
    int? tapped;
    await tester.pumpWidget(app(onTap: (i) => tapped = i));
    await tester.tap(find.byIcon(Icons.cloud_upload_outlined));
    await tester.pump();
    expect(tapped, 2);
  });

  testWidgets('the selected tab sits on a soft brand circle', (tester) async {
    await tester.pumpWidget(app(index: 1));
    final selected = circleOf(tester, Icons.schedule_rounded);
    expect(selected.color, brand.withValues(alpha: DotarOpacity.softFill));
    expect(selected.shape, const CircleBorder());
    expect(
      tester.widget<Icon>(find.byIcon(Icons.schedule_rounded)).color,
      brand,
    );
    expect(circleOf(tester, Icons.home_outlined).color, Colors.transparent);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
      theme.colorScheme.onSurfaceVariant,
    );
  });

  testWidgets('screen readers hear each tab and which is selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(index: 1));
    expect(
      tester.getSemantics(find.byTooltip('Historial')),
      matchesSemantics(
        label: 'Historial',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('the bar floats: rounded, outlined, on the surface', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    final bar = tester.widget<Container>(
      find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).borderRadius ==
                BorderRadius.circular(DotarRadii.pill),
      ),
    );
    final decoration = bar.decoration! as BoxDecoration;
    expect(decoration.color, theme.colorScheme.surface);
    expect(
      decoration.border,
      Border.all(color: theme.colorScheme.outlineVariant),
    );
    expect(decoration.boxShadow!.single.color, DotarColors.barShadow);
    expect(tester.getSize(find.byWidget(bar)).height, DotarSizes.pillBar);
  });

  testWidgets('without an action there is no middle button', (tester) async {
    await tester.pumpWidget(app());
    expect(find.byTooltip('Nueva carga'), findsNothing);
    expect(find.byType(IconButton), findsNWidgets(tabs.length));
  });

  testWidgets('the action is a brand button in the middle', (tester) async {
    var pressed = 0;
    await tester.pumpWidget(app(action: upload(() => pressed++)));
    final button = circleOf(tester, Icons.add_rounded);
    expect(button.color, brand);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.add_rounded)).color,
      DotarTheme.onBrand(brand),
    );
    expect(
      tester.getSize(find.byTooltip('Nueva carga')).width,
      DotarSizes.barAction,
    );
    final barCenter = tester.getCenter(find.byType(DotarBottomBar)).dx;
    expect(
      tester.getCenter(find.byIcon(Icons.add_rounded)).dx,
      closeTo(barCenter, 1),
    );
    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(pressed, 1);
  });

  test('only the pill layout takes an action', () {
    expect(
      () => DotarBottomBar(
        items: tabs,
        currentIndex: 0,
        onTap: (_) {},
        action: upload(() {}),
      ),
      throwsAssertionError,
    );
  });
}

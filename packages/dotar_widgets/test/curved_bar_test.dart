import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const brand = Color(0xFFE8501B);

const tabs = [
  DotarBottomBarItem(icon: Icons.grid_view_rounded, label: 'MESAS'),
  DotarBottomBarItem(icon: Icons.restaurant_menu_rounded, label: 'MENÚ'),
  DotarBottomBarItem(icon: Icons.receipt_long_rounded, label: 'PEDIDOS'),
];

Widget app({
  List<DotarBottomBarItem> items = tabs,
  int index = 0,
  ValueChanged<int>? onTap,
}) => MaterialApp(
  theme: DotarTheme.light(brand: brand),
  home: Scaffold(
    extendBody: true,
    bottomNavigationBar: DotarBottomBar(
      items: items,
      currentIndex: index,
      onTap: onTap ?? (_) {},
    ),
  ),
);

/// The circle that rises out of the notch, drawn with the selected tab.
Finder raisedButton() => find.byWidgetPredicate(
  (w) => w is Material && w.type == MaterialType.circle,
);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('curved is the default layout, with every label', (tester) async {
    await tester.pumpWidget(app());
    final bar = tester.widget<DotarBottomBar>(find.byType(DotarBottomBar));
    expect(bar.style, DotarBottomBarStyle.curved);
    for (final tab in tabs) {
      expect(find.text(tab.label), findsOneWidget);
    }
    expect(
      tester.getSize(find.byType(DotarBottomBar)).height,
      DotarSizes.curvedBar,
    );
  });

  testWidgets('the selected tab rises in a brand circle with its icon', (
    tester,
  ) async {
    await tester.pumpWidget(app(index: 1));
    final circle = tester.widget<Material>(raisedButton());
    expect(circle.color, brand);
    expect(
      find.descendant(
        of: raisedButton(),
        matching: find.byIcon(Icons.restaurant_menu_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the other tabs are drawn at the inactive opacity', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    final onBrand = DotarTheme.onBrand(brand);
    final inactive = onBrand.withValues(alpha: DotarOpacity.inactive);
    expect(tester.widget<Text>(find.text('MESAS')).style?.color, onBrand);
    expect(tester.widget<Text>(find.text('MENÚ')).style?.color, inactive);
    final icon = tester.widget<Icon>(
      find.byIcon(Icons.receipt_long_rounded).last,
    );
    expect(icon.color, inactive);
    expect(icon.size, DotarSizes.barIcon);
  });

  testWidgets('labels are the bundled font, micro and tracked', (tester) async {
    await tester.pumpWidget(app());
    final style = tester.widget<Text>(find.text('PEDIDOS')).style!;
    expect(style.fontFamily, 'packages/dotar_theme/PlusJakartaSans');
    expect(style.fontSize, DotarTypography.micro);
    expect(style.fontWeight, FontWeight.bold);
    expect(style.letterSpacing, DotarTypography.labelTracking);
  });

  testWidgets('tapping a tab reports its index', (tester) async {
    int? tapped;
    await tester.pumpWidget(app(onTap: (i) => tapped = i));
    await tester.tap(find.text('PEDIDOS'));
    await settle(tester);
    expect(tapped, 2);
  });

  testWidgets('the circle slides to the new selection', (tester) async {
    await tester.pumpWidget(app());
    final start = tester.getCenter(raisedButton()).dx;
    await tester.pumpWidget(app(index: 2));
    await settle(tester);
    final width = tester.getSize(find.byType(DotarBottomBar)).width;
    expect(tester.getCenter(raisedButton()).dx, closeTo(width * 5 / 6, 1));
    expect(start, closeTo(width / 6, 1));
  });

  testWidgets('a tab added or removed keeps every position right', (
    tester,
  ) async {
    // DEAM-Resto rebuilt the whole bar on a new tab count: the package it
    // used read the count once.
    await tester.pumpWidget(app(index: 2));
    await settle(tester);
    const four = [
      ...tabs,
      DotarBottomBarItem(icon: Icons.campaign_rounded, label: 'AVISOS'),
    ];
    await tester.pumpWidget(app(items: four, index: 3));
    await settle(tester);
    final width = tester.getSize(find.byType(DotarBottomBar)).width;
    expect(tester.getCenter(raisedButton()).dx, closeTo(width * 7 / 8, 1));
    expect(tester.getCenter(find.text('AVISOS')).dx, closeTo(width * 7 / 8, 1));
  });

  testWidgets('it is transparent behind the curve', (tester) async {
    await tester.pumpWidget(app());
    final behind = tester.widget<Container>(
      find.descendant(
        of: find.byType(DotarBottomBar),
        matching: find.byWidgetPredicate(
          (w) => w is Container && w.color == Colors.transparent,
        ),
      ),
    );
    expect(behind.color, Colors.transparent);
  });
}

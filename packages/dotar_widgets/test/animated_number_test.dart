import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget number, {bool disableAnimations = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: disableAnimations),
    child: Scaffold(body: Center(child: number)),
  ),
);

/// The number drawn now, parsed back from its text.
double shown(WidgetTester tester) => double.parse(
  tester
      .widget<Text>(find.byType(Text))
      .data!
      .replaceAll(RegExp(r'[^0-9.]'), ''),
);

void main() {
  testWidgets('it starts on its value, with two decimals by default', (
    tester,
  ) async {
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 1500)));
    expect(find.text('1500.00'), findsOneWidget);
  });

  testWidgets('a new value counts up from the old one', (tester) async {
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 100)));
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 200)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), allOf(greaterThan(100), lessThan(200)));
    await tester.pump(DotarMotion.numberChange);
    expect(find.text('200.00'), findsOneWidget);
  });

  testWidgets('and down as well', (tester) async {
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 200)));
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 50)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), allOf(greaterThan(50), lessThan(200)));
    await tester.pump(DotarMotion.numberChange);
    expect(find.text('50.00'), findsOneWidget);
  });

  test('it counts with the token duration and curve, as DEAM-Resto', () {
    const number = DotarAnimatedNumber(value: 1);
    expect(number.duration, DotarMotion.numberChange);
    expect(number.curve, DotarMotion.numberChangeCurve);
  });

  testWidgets('format, prefix and suffix shape every step', (tester) async {
    String pesos(double v) => v.toStringAsFixed(0);
    await tester.pumpWidget(
      app(
        DotarAnimatedNumber(
          value: 10,
          formatValue: pesos,
          prefix: r'$ ',
          suffix: ' ARS',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
    expect(find.text(r'$ 10 ARS'), findsOneWidget);
    expect(tester.widget<Text>(find.byType(Text)).style?.fontSize, 20);
  });

  testWidgets('screen readers hear the final value, not each step', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 100)));
    await tester.pumpWidget(app(const DotarAnimatedNumber(value: 200)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('200.00'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('with animations off it shows the new value at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const DotarAnimatedNumber(value: 100), disableAnimations: true),
    );
    await tester.pumpWidget(
      app(const DotarAnimatedNumber(value: 200), disableAnimations: true),
    );
    await tester.pump();
    expect(find.text('200.00'), findsOneWidget);
  });

  testWidgets('maxWidth shrinks a number that does not fit, never cuts it', (
    tester,
  ) async {
    const maxWidth = 3 * DotarSizes.perCentimeter;
    await tester.pumpWidget(
      app(
        const DotarAnimatedNumber(
          value: 123456789,
          style: TextStyle(fontSize: 40),
          maxWidth: maxWidth,
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(DotarAnimatedNumber)).width,
      lessThanOrEqualTo(maxWidth),
    );
    expect(find.text('123456789.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without maxWidth a number takes the width it needs', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const DotarAnimatedNumber(
          value: 123456789,
          style: TextStyle(fontSize: 40),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(DotarAnimatedNumber)).width,
      greaterThan(3 * DotarSizes.perCentimeter),
    );
  });
}

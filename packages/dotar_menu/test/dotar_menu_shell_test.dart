import 'package:dotar_menu/dotar_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The shell's motion as DEAM-Resto's `HomeShell` draws it, and the rules
/// its drawer tests pin: a tap on the app closes the menu, the app takes no
/// input while the menu is open, and a second close does not reopen it
/// (DEAM-Resto #211).
void main() {
  late DotarMenuController controller;
  late int pressed;

  setUp(() {
    controller = DotarMenuController();
    pressed = 0;
  });

  Future<void> pumpShell(
    WidgetTester tester, {
    bool closeOnSwipe = true,
    bool? openOnSwipe,
    Widget? app,
  }) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // The test font draws every glyph 1em wide; halved text measures
        // what the menu's 240 px column holds, not that font.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(0.5)),
          child: child!,
        ),
        home: DotarMenuShell(
          controller: controller,
          closeOnSwipe: closeOnSwipe,
          openOnSwipe: openOnSwipe ?? true,
          menu: const DotarMenu(),
          // The whole app is one button, so it can be pressed wherever it
          // still shows when the menu pushes it aside.
          child:
              app ??
              Scaffold(
                body: InkWell(
                  onTap: () => pressed++,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('app'),
                        Builder(
                          builder: (context) => TextButton(
                            onPressed: () =>
                                DotarMenuController.of(context).toggle(),
                            child: const Text('menu'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  /// The menu animates without end, so pumpAndSettle never settles; past the
  /// 300 ms of the shell is enough.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// On the right of the 400 px screen, where the open app still shows: it
  /// starts about 275 px from the left at that height.
  const onTheOpenApp = Offset(370, 400);

  Finder appTransform() =>
      find.ancestor(of: find.text('app'), matching: find.byType(Transform));

  /// DEAM-Resto's transform of the app at [value] of the animation.
  Matrix4 shifted(double value) => Matrix4.identity()
    ..setEntry(3, 2, 0.001)
    ..translateByDouble(250.0 * value, -30.0 * value, 0.0, 1.0)
    ..scaleByDouble(
      1.0 - value * 0.15,
      1.0 - value * 0.15,
      1.0 - value * 0.15,
      1.0,
    )
    ..rotateZ(value * 0.1745);

  testWidgets('opening slides, shrinks and tilts the app aside in 300 ms '
      'easeInOut, and closing returns it untouched', (tester) async {
    await pumpShell(tester);
    expect(appTransform(), findsNothing);
    expect(find.byType(DotarMenu), findsNothing);

    controller.open();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 75));
    expect(
      tester.widget<Transform>(appTransform().first).transform,
      matrixMoreOrLessEquals(shifted(Curves.easeInOut.transform(0.25))),
    );

    await tester.pump(const Duration(milliseconds: 225));
    expect(controller.isOpen, isTrue);
    expect(find.byType(DotarMenu), findsOneWidget);
    final transform = tester.widget<Transform>(appTransform().first);
    expect(transform.transform, matrixMoreOrLessEquals(shifted(1)));
    expect(transform.alignment, const Alignment(-1.0, 0.4));
    final frame = tester.widget<Container>(
      find
          .descendant(
            of: appTransform().first,
            matching: find.byType(Container),
          )
          .first,
    );
    expect(
      frame.decoration,
      BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFF1E1E2C), width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 30,
            spreadRadius: 5,
          ),
        ],
      ),
    );

    controller.close();
    await settle(tester);
    expect(appTransform(), findsNothing);
    expect(
      tester.getCenter(find.text('app')).dx,
      moreOrLessEquals(200, epsilon: 1),
    );
    // Closed, the menu leaves the tree, and its endless animation with it.
    expect(find.byType(DotarMenu), findsNothing);
  });

  testWidgets('a tap on the app closes the menu', (tester) async {
    await pumpShell(tester);
    controller.open();
    await settle(tester);
    expect(appTransform(), findsOneWidget);

    await tester.tapAt(onTheOpenApp);
    await settle(tester);

    expect(controller.isOpen, isFalse);
    expect(appTransform(), findsNothing);
  });

  group('a swipe left closes the open menu (DEAM Preventa)', () {
    /// The open app's slide right, read off its transform.
    double appSlide(WidgetTester tester) => tester
        .widget<Transform>(appTransform().first)
        .transform
        .getTranslation()
        .x;

    Future<void> pumpOpen(
      WidgetTester tester, {
      bool closeOnSwipe = true,
    }) async {
      await pumpShell(tester, closeOnSwipe: closeOnSwipe);
      controller.open();
      await settle(tester);
    }

    testWidgets('starting on the open app', (tester) async {
      await pumpOpen(tester);
      await tester.dragFrom(onTheOpenApp, const Offset(-200, 0));
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
    });

    testWidgets('starting on the menu', (tester) async {
      await pumpOpen(tester);
      await tester.dragFrom(const Offset(120, 400), const Offset(-150, 0));
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
    });

    testWidgets('the app follows the finger while it drags', (tester) async {
      await pumpOpen(tester);
      final gesture = await tester.startGesture(onTheOpenApp);
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-50, 0));
      await tester.pump();
      expect(controller.isOpen, isTrue);
      expect(appSlide(tester), lessThan(250));
      expect(appSlide(tester), greaterThan(0));
      await gesture.up();
      await settle(tester);
    });

    testWidgets('a short, slow swipe leaves it open and the app springs '
        'back', (tester) async {
      await pumpOpen(tester);
      await tester.timedDragFrom(
        onTheOpenApp,
        const Offset(-60, 0),
        const Duration(seconds: 1),
      );
      await settle(tester);
      expect(controller.isOpen, isTrue);
      expect(appSlide(tester), moreOrLessEquals(250));
    });

    testWidgets('a short, fast flick closes it', (tester) async {
      await pumpOpen(tester);
      await tester.flingFrom(onTheOpenApp, const Offset(-60, 0), 1000);
      await settle(tester);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a swipe right does nothing', (tester) async {
      await pumpOpen(tester);
      await tester.dragFrom(const Offset(120, 400), const Offset(150, 0));
      await settle(tester);
      expect(controller.isOpen, isTrue);
      expect(appSlide(tester), moreOrLessEquals(250));
    });

    testWidgets('closeOnSwipe: false keeps it open; a tap still closes it', (
      tester,
    ) async {
      await pumpOpen(tester, closeOnSwipe: false);
      await tester.dragFrom(onTheOpenApp, const Offset(-200, 0));
      await settle(tester);
      expect(controller.isOpen, isTrue);
      expect(appSlide(tester), moreOrLessEquals(250));

      await tester.tapAt(onTheOpenApp);
      await settle(tester);
      expect(controller.isOpen, isFalse);
    });
  });

  group('a swipe right opens the closed menu', () {
    double appSlide(WidgetTester tester) => tester
        .widget<Transform>(appTransform().first)
        .transform
        .getTranslation()
        .x;

    const onTheApp = Offset(100, 400);

    testWidgets('the app follows the finger and it opens past half the '
        'way', (tester) async {
      await pumpShell(tester);
      final gesture = await tester.startGesture(onTheApp);
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(50, 0));
      await tester.pump();
      expect(controller.isOpen, isFalse);
      expect(appSlide(tester), greaterThan(0));
      expect(appSlide(tester), lessThan(250));
      expect(find.byType(DotarMenu), findsOneWidget);
      await gesture.moveBy(const Offset(150, 0));
      await gesture.up();
      await settle(tester);
      expect(controller.isOpen, isTrue);
      expect(appSlide(tester), moreOrLessEquals(250));
    });

    testWidgets('a short, slow swipe springs back closed', (tester) async {
      await pumpShell(tester);
      await tester.timedDragFrom(
        onTheApp,
        const Offset(60, 0),
        const Duration(seconds: 1),
      );
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
      expect(find.byType(DotarMenu), findsNothing);
    });

    testWidgets('a short, fast flick opens it', (tester) async {
      await pumpShell(tester);
      await tester.flingFrom(onTheApp, const Offset(60, 0), 1000);
      await settle(tester);
      expect(controller.isOpen, isTrue);
    });

    testWidgets('a swipe left does nothing', (tester) async {
      await pumpShell(tester);
      await tester.flingFrom(
        const Offset(300, 400),
        const Offset(-200, 0),
        1000,
      );
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
    });

    testWidgets('openOnSwipe: false keeps it closed', (tester) async {
      await pumpShell(tester, openOnSwipe: false);
      await tester.dragFrom(onTheApp, const Offset(250, 0));
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
    });

    testWidgets('a horizontal scrollable inside the app keeps its own '
        'drag', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pumpShell(
        tester,
        app: Scaffold(
          body: ListView(
            controller: scroll,
            scrollDirection: Axis.horizontal,
            children: [
              for (var i = 0; i < 20; i++)
                SizedBox(width: 100, child: Text('chip $i')),
            ],
          ),
        ),
      );
      scroll.jumpTo(600);
      await tester.pump();
      await tester.dragFrom(const Offset(200, 20), const Offset(150, 0));
      await settle(tester);
      expect(scroll.offset, lessThan(600));
      expect(controller.isOpen, isFalse);
      expect(appTransform(), findsNothing);
    });
  });

  group("the app's State survives the menu moving", () {
    late int inits;

    Future<void> pumpStateful(WidgetTester tester) async {
      inits = 0;
      await pumpShell(
        tester,
        app: Scaffold(body: _Stateful(onInit: () => inits++)),
      );
      await tester.tap(find.byType(_Stateful));
      await tester.pump();
      expect(find.text('count 1'), findsOneWidget);
    }

    testWidgets('a short swipe right that springs back', (tester) async {
      await pumpStateful(tester);
      await tester.timedDragFrom(
        const Offset(100, 400),
        const Offset(60, 0),
        const Duration(seconds: 1),
      );
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(find.text('count 1'), findsOneWidget);
      expect(inits, 1);
    });

    testWidgets('swipe open, then swipe closed', (tester) async {
      await pumpStateful(tester);
      await tester.dragFrom(const Offset(100, 400), const Offset(250, 0));
      await settle(tester);
      expect(controller.isOpen, isTrue);
      expect(find.text('count 1'), findsOneWidget);
      await tester.dragFrom(onTheOpenApp, const Offset(-200, 0));
      await settle(tester);
      expect(controller.isOpen, isFalse);
      expect(find.text('count 1'), findsOneWidget);
      expect(inits, 1);
    });

    testWidgets('the controller opens and closes it', (tester) async {
      await pumpStateful(tester);
      controller.open();
      await settle(tester);
      controller.close();
      await settle(tester);
      expect(find.text('count 1'), findsOneWidget);
      expect(inits, 1);
    });
  });

  testWidgets('the app takes no input while the menu is open', (tester) async {
    await pumpShell(tester);
    controller.open();
    await settle(tester);

    await tester.tapAt(onTheOpenApp);
    await settle(tester);
    expect(pressed, 0);

    // Closed by that tap, it takes the next one.
    await tester.tapAt(onTheOpenApp);
    await tester.pump();
    expect(pressed, 1);
  });

  testWidgets('a second close keeps the menu closed (DEAM-Resto #211)', (
    tester,
  ) async {
    await pumpShell(tester);
    controller.open();
    await settle(tester);
    var notified = 0;
    controller.addListener(() => notified++);

    controller.close();
    controller.close();
    await settle(tester);

    expect(controller.isOpen, isFalse);
    expect(notified, 1);
    expect(appTransform(), findsNothing);
  });

  testWidgets('the app reaches the controller through the scope: its button '
      'toggles the menu open and closed', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.text('menu'));
    await settle(tester);
    expect(controller.isOpen, isTrue);
    expect(appTransform(), findsOneWidget);

    controller.toggle();
    await settle(tester);
    expect(controller.isOpen, isFalse);
    expect(appTransform(), findsNothing);
  });

  // A real app's child: its own Navigator, with a Scaffold that has a bottom
  // bar (InvoiceLens, v0.2.1).
  group('with an app that has its own Navigator and bottom bar', () {
    const barKey = Key('bar');
    late int barTaps;

    Future<void> pumpApp(WidgetTester tester) async {
      barTaps = 0;
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: DotarMenuShell(
            controller: controller,
            menu: DotarMenu(
              items: [
                DotarMenuItem(
                  icon: Icons.home_rounded,
                  label: 'Inicio',
                  selected: true,
                  onTap: () {},
                ),
              ],
            ),
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  bottomNavigationBar: SizedBox(
                    key: barKey,
                    height: 60,
                    child: InkWell(onTap: () => barTaps++),
                  ),
                  body: Center(
                    child: TextButton(
                      onPressed: () => ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('saved'))),
                      child: const Text('save'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets("the app's SnackBar sits above its bottom bar, and the bar "
        'still takes taps', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('save'));
      await settle(tester);

      expect(find.text('saved'), findsOneWidget);
      expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(barKey)).top),
      );
      await tester.tap(find.byKey(barKey));
      expect(barTaps, 1);
    });

    testWidgets('screen readers hear the open menu', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpApp(tester);

      controller.open();
      await settle(tester);

      expect(
        tester.getSemantics(find.text('Inicio')),
        isSemantics(label: 'Inicio', isSelected: true),
      );
      semantics.dispose();
    });
  });

  group('with a bottomBar given to the shell (DEAM Preventa)', () {
    const pageKey = Key('page');
    const barKey = Key('bar');
    late int barTaps;
    late EdgeInsets pagePadding;

    setUp(() => barTaps = 0);

    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: DotarMenuShell(
            controller: controller,
            menu: const DotarMenu(),
            // A curved bar is transparent above its curve, like this one.
            bottomBar: SizedBox(
              key: barKey,
              height: 65,
              child: InkWell(onTap: () => barTaps++),
            ),
            child: Scaffold(
              key: pageKey,
              body: Builder(
                builder: (context) {
                  pagePadding = MediaQuery.paddingOf(context);
                  return Center(
                    child: TextButton(
                      onPressed: () => ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(const SnackBar(content: Text('saved'))),
                      child: const Text('save'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('the page runs behind the bar, so it shows through the '
        "bar's curve, and is told the bar covers its bottom", (tester) async {
      await pumpApp(tester);

      expect(
        tester.getRect(find.byKey(pageKey)),
        const Rect.fromLTWH(0, 0, 400, 800),
      );
      expect(
        tester.getRect(find.byKey(barKey)),
        const Rect.fromLTWH(0, 735, 400, 65),
      );
      expect(pagePadding.bottom, 65);
    });

    testWidgets("the app's SnackBar sits above the bar, and the bar takes "
        'taps', (tester) async {
      await pumpApp(tester);

      await tester.tap(find.text('save'));
      await settle(tester);

      expect(find.text('saved'), findsOneWidget);
      expect(
        tester.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(barKey)).top),
      );
      await tester.tap(find.byKey(barKey));
      expect(barTaps, 1);
    });

    testWidgets('the bar moves aside with the app when the menu opens', (
      tester,
    ) async {
      await pumpApp(tester);

      controller.open();
      await settle(tester);

      expect(
        find.ancestor(of: find.byKey(barKey), matching: find.byType(Transform)),
        findsWidgets,
      );
      expect(
        tester.getRect(find.byKey(barKey)).left,
        greaterThan(tester.getRect(find.byKey(barKey)).width * 0.5),
      );
    });
  });
}

class _Stateful extends StatefulWidget {
  const _Stateful({required this.onInit});
  final VoidCallback onInit;

  @override
  State<_Stateful> createState() => _StatefulState();
}

class _StatefulState extends State<_Stateful> {
  var _count = 0;

  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => setState(() => _count++),
    child: Center(child: Text('count $_count')),
  );
}

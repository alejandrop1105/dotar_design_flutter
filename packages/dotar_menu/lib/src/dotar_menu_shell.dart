import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

import 'dotar_menu_controller.dart';

/// The app with the side menu behind it, as DEAM-Resto's `HomeShell` draws
/// it: opening the menu slides the app [slide] px right and [lift] px up,
/// shrinks it to [scale], tilts it [rotation] radians and rounds its corners,
/// over [duration] with [curve]. Closed, the app is drawn as it is, with no
/// transform; open, it takes no input and a tap on it closes the menu.
///
/// Both gestures are on by default. Open, a swipe left on the menu or on the
/// app closes it ([closeOnSwipe]): the app follows the finger and, on release,
/// closes when it came back at least [DotarShell.swipeCloseFraction] of the
/// way or was flung left at [DotarShell.swipeCloseVelocity], and springs back
/// open otherwise. Closed, a swipe right on the app opens it the same way
/// ([openOnSwipe]), and a swipe left does nothing. A horizontal scrollable
/// inside the app keeps winning its own drags.
///
/// [controller] opens and closes it, and the shell hands it down to [menu]
/// and [child] through a [DotarMenuScope].
///
/// A [bottomBar] given here sits over the bottom of the app on every screen
/// and moves aside with it: the app runs behind the bar, so whatever the bar
/// leaves transparent, such as the curve of a curved `DotarBottomBar`, shows
/// the screen and not a solid background.
class DotarMenuShell extends StatefulWidget {
  const DotarMenuShell({
    super.key,
    required this.controller,
    required this.menu,
    required this.child,
    this.duration = DotarMotion.menuToggle,
    this.curve = DotarMotion.menuToggleCurve,
    this.slide = DotarShell.slide,
    this.lift = DotarShell.lift,
    this.scale = DotarShell.scale,
    this.rotation = DotarShell.rotation,
    this.borderRadius = DotarRadii.shell,
    this.backgroundColor = DotarColors.surfaceDeep,
    this.closeOnSwipe = true,
    this.openOnSwipe = true,
    this.bottomBar,
  });

  final DotarMenuController controller;

  /// What the app uncovers, usually a [DotarMenu]. Built only while the menu
  /// is open or moving.
  final Widget menu;

  /// The app, usually a [Scaffold]: it paints its own background and shows
  /// its own SnackBars, since the shell has no Scaffold.
  final Widget child;

  final Duration duration;
  final Curve curve;

  /// How far right the open app moves.
  final double slide;

  /// How far up the open app moves.
  final double lift;

  /// The open app's size, a fraction of the screen's.
  final double scale;

  /// The open app's tilt in radians, ~10°.
  final double rotation;

  /// The open app's corner radius.
  final double borderRadius;

  /// Behind the menu, and the open app's border.
  final Color backgroundColor;

  /// Whether a swipe left closes the open menu.
  final bool closeOnSwipe;

  /// Whether a swipe right on the app opens the closed menu.
  final bool openOnSwipe;

  /// The app's bottom navigation, usually a `DotarBottomBar`, shown over
  /// the bottom of [child] on every screen. [child] runs behind it and reads
  /// the bar's height as its bottom padding (`MediaQuery.paddingOf`), so
  /// lists scroll clear of it and SnackBars rise above it. Null leaves it out.
  final Widget? bottomBar;

  @override
  State<DotarMenuShell> createState() => _DotarMenuShellState();
}

class _DotarMenuShellState extends State<DotarMenuShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final CurvedAnimation _animation;

  /// A finger is moving the app, so the menu behind has to be built.
  bool _dragging = false;

  /// Closed, the app is built bare; moving, inside the transform. A global
  /// key lets Flutter move its subtree between the two, with its State,
  /// instead of unmounting it: one constant structure would need the
  /// transform's layers painted at rest too.
  final _appKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.controller.isOpen ? 1.0 : 0.0,
    )..addStatusListener(_onStatus);
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: widget.curve,
    );
    widget.controller.addListener(_onMenu);
  }

  @override
  void didUpdateWidget(DotarMenuShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _animationController.duration = widget.duration;
    _animation.curve = widget.curve;
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onMenu);
      widget.controller.addListener(_onMenu);
      _animate();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onMenu);
    _animation.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onMenu() {
    _animate();
    setState(() {});
  }

  void _animate() {
    if (widget.controller.isOpen) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  /// Closed, the menu leaves the tree, and its endless background animation
  /// with it. In DEAM-Resto it stayed built behind the app: its shell decided
  /// the menu's visibility when it built, and nothing rebuilt it when the
  /// closing animation ended.
  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed) setState(() {});
  }

  void _onDragStart(DragStartDetails details) {
    _animationController.stop();
    setState(() => _dragging = true);
  }

  void _onDragCancel() {
    setState(() => _dragging = false);
    _animate();
  }

  /// Moves the app with the finger: [slide] px of drag is the whole way.
  void _onDragUpdate(DragUpdateDetails details) {
    final shown = (_animation.value + details.primaryDelta! / widget.slide)
        .clamp(0.0, 1.0);
    _animationController.value = _progressShowing(shown);
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    final flungLeft = velocity <= -DotarShell.swipeCloseVelocity;
    final flungRight = velocity >= DotarShell.swipeCloseVelocity;
    setState(() => _dragging = false);
    if (widget.controller.isOpen) {
      final farEnough = _animation.value <= 1.0 - DotarShell.swipeCloseFraction;
      if (flungLeft || (farEnough && !flungRight)) {
        widget.controller.close();
      } else {
        _animate();
      }
    } else {
      final farEnough = _animation.value >= DotarShell.swipeCloseFraction;
      if (flungRight || (farEnough && !flungLeft)) {
        widget.controller.open();
      } else {
        _animate();
      }
    }
  }

  /// The animation's progress whose [curve] shows [shown], so the app sits
  /// under the finger while dragging and the release animates on from there
  /// with no jump. A bisection, for a curve that only rises, as easeInOut.
  double _progressShowing(double shown) {
    var low = 0.0;
    var high = 1.0;
    for (var i = 0; i < 20; i++) {
      final mid = (low + high) / 2;
      if (widget.curve.transform(mid) < shown) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return (low + high) / 2;
  }

  /// [DotarMenuShell.child], under its bar when there is one. The Scaffold's
  /// `extendBody` runs the child behind the bar and pads it by the bar's
  /// height; as the app's outermost Scaffold, it also shows the app's
  /// SnackBars above the bar.
  Widget get _app {
    final bar = widget.bottomBar;
    if (bar == null) return widget.child;
    return Scaffold(
      extendBody: true,
      body: widget.child,
      bottomNavigationBar: bar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isOpen = widget.controller.isOpen;
    final swipes = isOpen ? widget.closeOnSwipe : widget.openOnSwipe;
    return DotarMenuScope(
      controller: widget.controller,
      // A Material, not a Scaffold: the app's own Scaffold has to be the
      // outermost one, or the ScaffoldMessenger shows its SnackBars on the
      // shell's, over the app's bottom bar.
      child: Material(
        color: widget.backgroundColor,
        // With both swipes off, no drag recognizer competes with the app's
        // own gestures.
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: swipes ? _onDragStart : null,
          onHorizontalDragUpdate: swipes ? _onDragUpdate : null,
          onHorizontalDragEnd: swipes ? _onDragEnd : null,
          onHorizontalDragCancel: swipes ? _onDragCancel : null,
          child: Stack(
            children: [
              // The menu behind, hidden while the menu is closed.
              Visibility(
                visible:
                    isOpen || _dragging || _animationController.isAnimating,
                child: widget.menu,
              ),
              // The app, scaled and moved aside.
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  final value = _animation.value;
                  if (value == 0.0) return child!;
                  final scale = 1.0 - value * (1.0 - widget.scale);
                  final radius = value * widget.borderRadius;
                  return Transform(
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..translateByDouble(
                        widget.slide * value,
                        -widget.lift * value,
                        0.0,
                        1.0,
                      )
                      ..scaleByDouble(scale, scale, scale, 1.0)
                      ..rotateZ(value * widget.rotation),
                    alignment: const Alignment(-1.0, 0.4),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(radius),
                        border: radius > 0
                            ? Border.all(
                                color: widget.backgroundColor,
                                width: 2.5,
                              )
                            : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4 * value),
                            blurRadius: 30,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Material(
                        elevation: 0,
                        borderRadius: BorderRadius.circular(radius),
                        clipBehavior: Clip.antiAliasWithSaveLayer,
                        child: child,
                      ),
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: _appKey,
                  child: GestureDetector(
                    onTap: isOpen ? widget.controller.close : null,
                    child: AbsorbPointer(
                      absorbing: isOpen,
                      // A container stops the BlockSemantics of the app's route
                      // barriers here, before it drops the menu painted below.
                      child: Semantics(container: true, child: _app),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

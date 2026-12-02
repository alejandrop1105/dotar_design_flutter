import 'package:flutter/animation.dart';

/// Durations, curves and effects of the signature motion.
abstract final class DotarMotion {
  /// Opening or closing the menu.
  static const menuToggle = Duration(milliseconds: 300);
  static const menuToggleCurve = Curves.easeInOut;

  /// A selection or a switch changing state.
  static const selection = Duration(milliseconds: 300);

  /// One turn of the menu's animated background.
  static const backdropLoop = Duration(seconds: 3);

  /// The blur sigma over the menu's background.
  static const backdropBlur = 25.0;

  /// A bottom bar moving its selection to another tab.
  static const barSelection = Duration(milliseconds: 300);
  static const barSelectionCurve = Curves.easeOut;

  /// A number counting from its old value to its new one, as DEAM-Resto's
  /// totals do.
  static const numberChange = Duration(milliseconds: 400);
  static const numberChangeCurve = Curves.easeOutCubic;
}

/// Where the open app goes when the menu shell uncovers the menu.
abstract final class DotarShell {
  /// How far right, in logical pixels.
  static const slide = 250.0;

  /// How far up, in logical pixels.
  static const lift = 30.0;

  /// Its size, a fraction of the screen's.
  static const scale = 0.85;

  /// Its tilt in radians, ~10°.
  static const rotation = 0.1745;

  /// A swipe that takes the app at least this fraction of the way (left to
  /// close the open menu, right to open the closed one) completes when it
  /// lets go.
  static const swipeCloseFraction = 0.5;

  /// A swipe released at least this fast, in logical pixels per second,
  /// closes (left) or opens (right) the menu however short it was. Flutter's drawer uses the same.
  static const swipeCloseVelocity = 365.0;
}

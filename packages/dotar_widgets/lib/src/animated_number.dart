import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

/// A number that counts from its old value to its new one when it changes,
/// as DEAM-Resto's totals do (`frontendV2/lib/src/core/widgets/
/// animated_number.dart`).
///
/// ```dart
/// DotarAnimatedNumber(
///   value: cart.total,
///   formatValue: currency.format,
///   maxWidth: 3 * DotarSizes.perCentimeter, // never wider than 3 cm
/// )
/// ```
///
/// Screen readers hear the final value, not each step, and with the
/// system's animations off the new value shows at once.
class DotarAnimatedNumber extends StatelessWidget {
  const DotarAnimatedNumber({
    super.key,
    required this.value,
    this.style,
    this.formatValue,
    this.duration = DotarMotion.numberChange,
    this.curve = DotarMotion.numberChangeCurve,
    this.prefix = '',
    this.suffix = '',
    this.textAlign,
    this.maxWidth,
  });

  /// The number shown; a new one is counted to from the one before.
  final double value;

  final TextStyle? style;

  /// Turns each step into text, a currency format say. Null shows two
  /// decimals.
  final String Function(double value)? formatValue;

  /// How long the count takes.
  final Duration duration;

  final Curve curve;

  /// Before the number, such as "$ ".
  final String prefix;

  /// After the number, such as " u.".
  final String suffix;

  final TextAlign? textAlign;

  /// The widest the number may be, in logical pixels: a longer one shrinks
  /// to fit instead of overflowing. Null takes the width it needs.
  final double? maxWidth;

  String _text(double v) =>
      '$prefix${formatValue?.call(v) ?? v.toStringAsFixed(2)}$suffix';

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.disableAnimationsOf(context);
    Widget number = TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value),
      duration: animate ? duration : Duration.zero,
      curve: curve,
      builder: (context, step, _) =>
          Text(_text(step), style: style, textAlign: textAlign),
    );
    final maxWidth = this.maxWidth;
    if (maxWidth != null) {
      number = ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: FittedBox(fit: BoxFit.scaleDown, child: number),
      );
    }
    return Semantics(
      label: _text(value),
      child: ExcludeSemantics(child: number),
    );
  }
}

import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

/// Plus Jakarta Sans as this package bundles it (fonts/, OFL). A style that
/// names both [family] and [package] draws it in any app without the app
/// declaring the font.
abstract final class DotarFonts {
  static const family = DotarTypography.family;
  static const package = 'dotar_theme';
}

/// The design system's [ThemeData], light and dark.
///
/// Each app keeps its own brand: pass it as `brand`, or leave it out for
/// [DotarColors.brandDefault]. It is the theme's `colorScheme.primary`, which
/// the menu also draws with; the rest of the palette is derived from it.
abstract final class DotarTheme {
  static ThemeData light({Color brand = DotarColors.brandDefault}) =>
      _build(brand, Brightness.light);

  static ThemeData dark({Color brand = DotarColors.brandDefault}) =>
      _build(brand, Brightness.dark);

  /// Text and icons on [brand]: white on a dark brand, black on a light one.
  /// The themes' `onPrimary`, and what any widget drawn on the brand uses.
  static Color onBrand(Color brand) =>
      ThemeData.estimateBrightnessForColor(brand) == Brightness.dark
      ? Colors.white
      : Colors.black;

  static ThemeData _build(Color brand, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
    ).copyWith(primary: brand, onPrimary: onBrand(brand));
    return ThemeData(
      colorScheme: scheme,
      fontFamily: DotarFonts.family,
      package: DotarFonts.package,
    );
  }
}

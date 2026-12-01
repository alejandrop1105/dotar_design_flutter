/// The spacing scale, in logical pixels.
abstract final class DotarSpacing {
  static const xxs = 4.0;
  static const xs = 6.0;
  static const sm = 8.0;
  static const md = 10.0;
  static const lg = 12.0;
  static const xl = 16.0;
  static const xxl = 24.0;

  /// A wide gap between blocks, such as the menu's top and its items.
  static const gap = 50.0;

  /// Under a floating bottom bar, above the screen's edge.
  static const barBottom = 14.0;
}

/// Fixed sizes, in logical pixels.
abstract final class DotarSizes {
  /// The menu's content column.
  static const menuWidth = 240.0;

  /// An avatar's diameter.
  static const avatar = 60.0;

  /// An avatar's brand ring.
  static const avatarBorder = 3.0;

  /// A small icon, next to secondary text.
  static const iconSmall = 18.0;

  /// An entry's icon.
  static const icon = 28.0;

  /// The curved bottom bar's height.
  static const curvedBar = 65.0;

  /// The pill bottom bar's height.
  static const pillBar = 64.0;

  /// A bottom bar tab's icon.
  static const barIcon = 26.0;

  /// A bottom bar's round action button.
  static const barAction = 56.0;

  /// Logical pixels in a centimeter: Flutter's nominal 96 per inch. A size
  /// asked in centimeters, "no more than 3 cm", is `3 * perCentimeter`.
  static const perCentimeter = 96 / 2.54;
}

/// Shadows of floating elements, in logical pixels.
abstract final class DotarElevation {
  /// A floating bar's shadow: its blur, and how far down it falls.
  static const barBlur = 30.0;
  static const barOffset = 10.0;

  /// A round action button's brand glow.
  static const actionBlur = 20.0;
  static const actionOffset = 8.0;
}

/// Corner radii, in logical pixels.
abstract final class DotarRadii {
  /// A selected entry's background.
  static const selection = 12.0;

  /// The app while the menu is open.
  static const shell = 30.0;

  /// Fully rounded ends, such as the pill bottom bar's.
  static const pill = 999.0;
}

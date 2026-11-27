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
}

/// Corner radii, in logical pixels.
abstract final class DotarRadii {
  /// A selected entry's background.
  static const selection = 12.0;

  /// The app while the menu is open.
  static const shell = 30.0;
}

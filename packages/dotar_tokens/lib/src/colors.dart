import 'package:flutter/material.dart';

/// Every color of the design system, named by the role it plays.
abstract final class DotarColors {
  /// The brand an app gets when it names none: Rgb(24, 84, 156). Each app
  /// may pass its own; the themes use it as `colorScheme.primary`.
  static const brandDefault = Color(0xFF18549C);

  /// The menu's dark base: its background, its gradient's base, the blur
  /// overlay, and what the shell shows behind the open app.
  static const surfaceDeep = Color(0xFF1E1E2C);

  /// The menu gradient's warm stop.
  static const gradientWarm = Color(0xFF4A2010);

  /// The menu gradient's cool stop.
  static const gradientCool = Color(0xFF102030);

  /// The menu's second orb, the one not drawn in the brand.
  static const orbAccent = Color(0xFF6C3BDB);

  /// Destructive actions, such as the logout.
  static const danger = Colors.redAccent;

  /// The light/dark switch while dark is on.
  static const darkModeAccent = Colors.amber;

  /// Text and icons on dark surfaces, from the most to the least emphasis.
  static const onDark = Colors.white;
  static const onDarkHigh = Colors.white70;
  static const onDarkMuted = Colors.white54;
  static const onDarkSubtle = Colors.white38;
  static const onDarkFaint = Colors.white24;

  /// An avatar with no photo, behind its initials.
  static const avatarPlaceholder = Color(0xFF424242);

  /// The soft shadow under a floating bar.
  static const barShadow = Color(0x1A0F172A);
}

/// The opacities colors are drawn with, by role.
abstract final class DotarOpacity {
  /// The [DotarColors.surfaceDeep] veil over the menu's blur.
  static const backdropOverlay = 0.15;

  /// [DotarColors.danger] on dark surfaces.
  static const danger = 0.7;

  /// A selected entry's brand fill.
  static const selectedFill = 0.2;

  /// A selected entry's brand border.
  static const selectedBorder = 0.6;

  /// How far the light brand is mixed from the brand toward white.
  static const brandLightMix = 0.2;

  /// The light/dark switch's track while dark is on.
  static const darkModeTrack = 0.3;

  /// A control that is not the selected one, such as a bottom bar's other
  /// tabs.
  static const inactive = 0.5;

  /// The brand glow under a bottom bar's action button.
  static const actionShadow = 0.35;

  /// A soft brand fill behind a selected control on a light surface.
  static const softFill = 0.1;
}

/// The typeface and the type scale, in logical pixels.
abstract final class DotarTypography {
  /// Plus Jakarta Sans; `dotar_theme` bundles its files.
  static const family = 'PlusJakartaSans';

  /// The smallest print: an app's version.
  static const micro = 10.0;

  /// Fine print: the company's signature.
  static const tiny = 11.0;

  /// Secondary text: subtitles, section titles, small actions.
  static const caption = 12.0;

  /// Main text: entries and labels.
  static const body = 16.0;

  /// A name or a heading.
  static const title = 18.0;

  /// Initials and other display text.
  static const display = 20.0;

  /// Letter spacing of upper-case labels, such as a bottom bar's.
  static const labelTracking = 1.0;
}

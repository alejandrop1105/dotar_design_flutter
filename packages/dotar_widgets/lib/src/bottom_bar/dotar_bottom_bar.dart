import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

part 'curved_bottom_bar.dart';
part 'pill_bottom_bar.dart';

/// The layouts of [DotarBottomBar], each the one a company app draws.
enum DotarBottomBarStyle {
  /// A brand-colored bar with a curved notch, as DEAM-Resto draws it: the
  /// selected tab rises in a circle that slides to the tab tapped, the other
  /// tabs fade to half, and behind the curve the page shows through.
  curved,

  /// A floating, fully rounded bar, as InvoiceLens draws it: the selected
  /// tab sits on a soft brand circle, and an optional [DotarBottomBarAction]
  /// is a round brand button in the middle.
  pill,
}

/// One tab of a [DotarBottomBar].
@immutable
class DotarBottomBarItem {
  const DotarBottomBarItem({required this.icon, required this.label});

  final IconData icon;

  /// Shown under the icon in [DotarBottomBarStyle.curved]; the tooltip and
  /// what screen readers announce in [DotarBottomBarStyle.pill].
  final String label;
}

/// The round button in the middle of a [DotarBottomBarStyle.pill] bar: an
/// action, such as a new upload, not a tab.
@immutable
class DotarBottomBarAction {
  const DotarBottomBarAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// Its tooltip and what screen readers announce.
  final String label;

  final VoidCallback onPressed;
}

/// The app's bottom navigation, in one of the [DotarBottomBarStyle] layouts.
///
/// The app owns the selection: it passes [currentIndex], usually worked out
/// from its route, and changes it in [onTap]. Put it in a `Scaffold`'s
/// `bottomNavigationBar`; the curved layout is transparent behind its curve,
/// so give that `Scaffold` `extendBody: true` for the page to show through.
class DotarBottomBar extends StatelessWidget {
  const DotarBottomBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.style = DotarBottomBarStyle.curved,
    this.action,
    this.brandColor,
  }) : assert(items.length > 0),
       assert(0 <= currentIndex && currentIndex < items.length),
       assert(
         action == null || style == DotarBottomBarStyle.pill,
         'Only the pill layout has an action button.',
       );

  final List<DotarBottomBarItem> items;

  /// The index into [items] of the tab the user is on.
  final int currentIndex;

  /// Called with the index of the tab tapped.
  final ValueChanged<int> onTap;

  final DotarBottomBarStyle style;

  /// The pill layout's middle button. Null leaves it out.
  final DotarBottomBarAction? action;

  /// The curved bar's color, or the pill's selection and action. Null is the
  /// theme's primary color.
  final Color? brandColor;

  @override
  Widget build(BuildContext context) {
    final brand = brandColor ?? Theme.of(context).colorScheme.primary;
    return switch (style) {
      DotarBottomBarStyle.curved => _CurvedBottomBar(
        items: items,
        currentIndex: currentIndex,
        onTap: onTap,
        brand: brand,
      ),
      DotarBottomBarStyle.pill => _PillBottomBar(
        items: items,
        currentIndex: currentIndex,
        onTap: onTap,
        action: action,
        brand: brand,
      ),
    };
  }
}

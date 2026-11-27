part of 'dotar_bottom_bar.dart';

/// The floating pill bar, as InvoiceLens draws it (`mobile/lib/app/
/// app_shell.dart`), with its fixed palette replaced by the theme and the
/// brand: the bar on the surface with an outline and a soft shadow, the
/// selected tab on a soft brand circle, and the action in the middle.
class _PillBottomBar extends StatelessWidget {
  const _PillBottomBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    required this.action,
    required this.brand,
  });

  final List<DotarBottomBarItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final DotarBottomBarAction? action;
  final Color brand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final action = this.action;
    Widget tab(int index) => _PillTab(
      item: items[index],
      selected: index == currentIndex,
      onTap: () => onTap(index),
      brand: brand,
    );
    // The action splits the tabs, the left half the smaller one.
    final left = action == null ? items.length : items.length ~/ 2;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DotarSpacing.xl,
          DotarSpacing.xs,
          DotarSpacing.xl,
          DotarSpacing.barBottom,
        ),
        child: Container(
          height: DotarSizes.pillBar,
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(DotarRadii.pill),
            boxShadow: const [
              BoxShadow(
                color: DotarColors.barShadow,
                blurRadius: DotarElevation.barBlur,
                offset: Offset(0, DotarElevation.barOffset),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < left; i++) tab(i),
              if (action != null) _PillAction(action: action, brand: brand),
              for (var i = left; i < items.length; i++) tab(i),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillTab extends StatelessWidget {
  const _PillTab({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.brand,
  });

  final DotarBottomBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final Color brand;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: item.label,
    selected: selected,
    excludeSemantics: true,
    child: Material(
      color: selected
          ? brand.withValues(alpha: DotarOpacity.softFill)
          : Colors.transparent,
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: item.label,
        onPressed: onTap,
        icon: Icon(
          item.icon,
          color: selected
              ? brand
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

class _PillAction extends StatelessWidget {
  const _PillAction({required this.action, required this.brand});

  final DotarBottomBarAction action;
  final Color brand;

  @override
  Widget build(BuildContext context) => Container(
    width: DotarSizes.barAction,
    height: DotarSizes.barAction,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: brand.withValues(alpha: DotarOpacity.actionShadow),
          blurRadius: DotarElevation.actionBlur,
          offset: const Offset(0, DotarElevation.actionOffset),
        ),
      ],
    ),
    child: Semantics(
      button: true,
      label: action.label,
      excludeSemantics: true,
      child: Material(
        color: brand,
        shape: const CircleBorder(),
        child: IconButton(
          tooltip: action.label,
          onPressed: action.onPressed,
          icon: Icon(
            action.icon,
            color: DotarTheme.onBrand(brand),
            size: DotarSizes.icon,
          ),
        ),
      ),
    ),
  );
}

import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

/// Brands to try the themes with: each Dotar app passes its own, and one with
/// none gets the default.
const brandPresets = <(String, Color)>[
  ('Dotar (por defecto)', DotarColors.brandDefault),
  ('Naranja DEAM', Color(0xFFF06D42)),
  ('Verde', Color(0xFF2E7D32)),
  ('Violeta', Color(0xFF7B1FA2)),
  ('Rojo', Color(0xFFC62828)),
  ('Amarillo claro', Color(0xFFFFE082)),
];

/// `#RRGGBB` of [color], plus its opacity when it is not opaque.
String hex(Color color) {
  final rgb = (color.toARGB32() & 0xFFFFFF)
      .toRadixString(16)
      .padLeft(6, '0')
      .toUpperCase();
  final alpha = (color.a * 100).round();
  return alpha == 100 ? '#$rgb' : '#$rgb $alpha%';
}

class BrandPicker extends StatelessWidget {
  const BrandPicker({super.key, required this.brand, required this.onChanged});

  final Color brand;
  final ValueChanged<Color> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Color>(
      tooltip: 'Marca',
      icon: Icon(Icons.circle, color: brand),
      onSelected: onChanged,
      itemBuilder: (context) => [
        for (final (name, color) in brandPresets)
          PopupMenuItem(
            value: color,
            child: Row(
              children: [
                Icon(Icons.circle, color: color),
                const SizedBox(width: DotarSpacing.lg),
                Expanded(child: Text(name)),
                Text(hex(color), style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(width: DotarSpacing.sm),
                Icon(
                  Icons.check_rounded,
                  color: color == brand ? null : Colors.transparent,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

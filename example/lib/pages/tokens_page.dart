import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

import '../brand_picker.dart';
import 'section.dart';

const _colors = <(String, Color)>[
  ('brandDefault', DotarColors.brandDefault),
  ('surfaceDeep', DotarColors.surfaceDeep),
  ('gradientWarm', DotarColors.gradientWarm),
  ('gradientCool', DotarColors.gradientCool),
  ('orbAccent', DotarColors.orbAccent),
  ('danger', DotarColors.danger),
  ('darkModeAccent', DotarColors.darkModeAccent),
  ('onDark', DotarColors.onDark),
  ('onDarkHigh', DotarColors.onDarkHigh),
  ('onDarkMuted', DotarColors.onDarkMuted),
  ('onDarkSubtle', DotarColors.onDarkSubtle),
  ('onDarkFaint', DotarColors.onDarkFaint),
  ('avatarPlaceholder', DotarColors.avatarPlaceholder),
];

const _opacities = <(String, double)>[
  ('backdropOverlay', DotarOpacity.backdropOverlay),
  ('danger', DotarOpacity.danger),
  ('selectedFill', DotarOpacity.selectedFill),
  ('selectedBorder', DotarOpacity.selectedBorder),
  ('brandLightMix', DotarOpacity.brandLightMix),
  ('darkModeTrack', DotarOpacity.darkModeTrack),
];

const _typeScale = <(String, double)>[
  ('display', DotarTypography.display),
  ('title', DotarTypography.title),
  ('body', DotarTypography.body),
  ('caption', DotarTypography.caption),
  ('tiny', DotarTypography.tiny),
  ('micro', DotarTypography.micro),
];

const _weights = <(String, FontWeight)>[
  ('Regular 400', FontWeight.w400),
  ('Medium 500', FontWeight.w500),
  ('SemiBold 600', FontWeight.w600),
  ('Bold 700', FontWeight.w700),
  ('ExtraBold 800', FontWeight.w800),
];

const _spacing = <(String, double)>[
  ('xxs', DotarSpacing.xxs),
  ('xs', DotarSpacing.xs),
  ('sm', DotarSpacing.sm),
  ('md', DotarSpacing.md),
  ('lg', DotarSpacing.lg),
  ('xl', DotarSpacing.xl),
  ('xxl', DotarSpacing.xxl),
  ('gap', DotarSpacing.gap),
];

const _sizes = <(String, double)>[
  ('menuWidth', DotarSizes.menuWidth),
  ('avatar', DotarSizes.avatar),
  ('avatarBorder', DotarSizes.avatarBorder),
  ('iconSmall', DotarSizes.iconSmall),
  ('icon', DotarSizes.icon),
];

const _radii = <(String, double)>[
  ('selection', DotarRadii.selection),
  ('shell', DotarRadii.shell),
];

final _motion = <(String, String)>[
  ('menuToggle', '${DotarMotion.menuToggle.inMilliseconds} ms'),
  ('menuToggleCurve', 'easeInOut'),
  ('selection', '${DotarMotion.selection.inMilliseconds} ms'),
  ('backdropLoop', '${DotarMotion.backdropLoop.inSeconds} s'),
  ('backdropBlur', 'sigma ${DotarMotion.backdropBlur.toStringAsFixed(0)}'),
];

TextStyle _jakarta(double size, [FontWeight? weight]) => TextStyle(
  fontFamily: DotarFonts.family,
  package: DotarFonts.package,
  fontSize: size,
  fontWeight: weight,
);

String _px(double value) =>
    '${value == value.roundToDouble() ? value.toStringAsFixed(0) : value} px';

/// Every token of `dotar_tokens`, drawn.
class TokensPage extends StatelessWidget {
  const TokensPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(DotarSpacing.xxl),
      children: [
        Section(
          title: 'Colores',
          child: Wrap(
            spacing: DotarSpacing.lg,
            runSpacing: DotarSpacing.lg,
            children: [
              for (final (name, color) in _colors)
                _Swatch(name: name, color: color),
            ],
          ),
        ),
        Section(
          title: 'Opacidades',
          child: Wrap(
            spacing: DotarSpacing.lg,
            runSpacing: DotarSpacing.lg,
            children: [
              for (final (name, alpha) in _opacities)
                _Swatch(
                  name: name,
                  color: scheme.primary.withValues(alpha: alpha),
                  label: '$alpha',
                ),
            ],
          ),
        ),
        Section(
          title: 'Tipografía: Plus Jakarta Sans',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (name, size) in _typeScale)
                Padding(
                  padding: const EdgeInsets.only(bottom: DotarSpacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(
                        width: 140,
                        child: Text(
                          '$name ${_px(size)}',
                          style: text.labelSmall,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          'Menú de Dotar Soluciones',
                          style: _jakarta(size, FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: DotarSpacing.lg),
              Wrap(
                spacing: DotarSpacing.xxl,
                children: [
                  for (final (name, weight) in _weights)
                    Text(name, style: _jakarta(DotarTypography.body, weight)),
                ],
              ),
            ],
          ),
        ),
        Section(
          title: 'Espaciado',
          child: Column(
            children: [
              for (final (name, value) in _spacing)
                _Bar(name: name, value: value, color: scheme.primary),
            ],
          ),
        ),
        Section(
          title: 'Tamaños',
          child: Column(
            children: [
              for (final (name, value) in _sizes)
                _Bar(name: name, value: value, color: scheme.tertiary),
            ],
          ),
        ),
        Section(
          title: 'Radios',
          child: Wrap(
            spacing: DotarSpacing.xxl,
            children: [
              for (final (name, radius) in _radii)
                Column(
                  children: [
                    Container(
                      width: 120,
                      height: 80,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        border: Border.all(color: scheme.primary),
                        borderRadius: BorderRadius.circular(radius),
                      ),
                    ),
                    const SizedBox(height: DotarSpacing.xxs),
                    Text('$name ${_px(radius)}', style: text.labelSmall),
                  ],
                ),
            ],
          ),
        ),
        Section(
          title: 'Movimiento',
          child: Column(
            children: [
              for (final (name, value) in [
                ..._motion,
                ('shell.slide', _px(DotarShell.slide)),
                ('shell.lift', _px(DotarShell.lift)),
                ('shell.scale', '${DotarShell.scale}'),
                ('shell.rotation', '${DotarShell.rotation} rad'),
              ])
                ListTile(dense: true, title: Text(name), trailing: Text(value)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, this.label});

  final String name;
  final Color color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 140,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A translucent color is drawn over the menu's dark base, where the
          // design system uses it.
          Container(
            width: double.infinity,
            height: 64,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: color.a < 1 ? DotarColors.surfaceDeep : null,
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(DotarRadii.selection),
            ),
            child: ColoredBox(color: color),
          ),
          const SizedBox(height: DotarSpacing.xxs),
          Text(name, style: text.labelLarge),
          Text(label ?? hex(color), style: text.labelSmall),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.name, required this.value, required this.color});

  final String name;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DotarSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 160,
            child: Text(
              '$name ${_px(value)}',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          Container(width: value, height: DotarSpacing.lg, color: color),
        ],
      ),
    );
  }
}

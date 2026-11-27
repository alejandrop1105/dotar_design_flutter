import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

import '../brand_picker.dart';

/// Both themes side by side, built from the same [brand], on sample
/// components.
class ThemesPage extends StatelessWidget {
  const ThemesPage({super.key, required this.brand});

  final Color brand;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(DotarSpacing.xxl),
      child: Wrap(
        spacing: DotarSpacing.xxl,
        runSpacing: DotarSpacing.xxl,
        children: [
          _ThemePanel(
            title: 'Claro',
            theme: DotarTheme.light(brand: brand),
          ),
          _ThemePanel(
            title: 'Oscuro',
            theme: DotarTheme.dark(brand: brand),
          ),
        ],
      ),
    );
  }
}

class _ThemePanel extends StatefulWidget {
  const _ThemePanel({required this.title, required this.theme});

  final String title;
  final ThemeData theme;

  @override
  State<_ThemePanel> createState() => _ThemePanelState();
}

class _ThemePanelState extends State<_ThemePanel> {
  var _switch = true;
  var _check = true;
  var _slider = 0.6;
  var _chip = true;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: widget.theme,
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          final text = Theme.of(context).textTheme;
          return SizedBox(
            width: 560,
            child: Material(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(DotarRadii.selection),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(DotarSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.title, style: text.headlineMedium),
                    const SizedBox(height: DotarSpacing.xl),
                    _Roles(scheme: scheme),
                    const SizedBox(height: DotarSpacing.xxl),
                    Text('Título grande', style: text.headlineSmall),
                    Text('Título de sección', style: text.titleMedium),
                    Text(
                      'Texto de cuerpo: así se ve un párrafo en este tema.',
                      style: text.bodyMedium,
                    ),
                    Text('ETIQUETA PEQUEÑA', style: text.labelSmall),
                    const SizedBox(height: DotarSpacing.xl),
                    Wrap(
                      spacing: DotarSpacing.sm,
                      runSpacing: DotarSpacing.sm,
                      children: [
                        FilledButton(
                          onPressed: () {},
                          child: const Text('Guardar'),
                        ),
                        FilledButton.tonal(
                          onPressed: () {},
                          child: const Text('Tonal'),
                        ),
                        OutlinedButton(
                          onPressed: () {},
                          child: const Text('Cancelar'),
                        ),
                        TextButton(onPressed: () {}, child: const Text('Más')),
                        IconButton.filled(
                          onPressed: () {},
                          icon: const Icon(Icons.add_rounded),
                        ),
                        const FilledButton(
                          onPressed: null,
                          child: Text('Deshabilitado'),
                        ),
                      ],
                    ),
                    const SizedBox(height: DotarSpacing.xl),
                    const TextField(
                      decoration: InputDecoration(
                        labelText: 'Cliente',
                        hintText: 'Nombre o CUIT',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: DotarSpacing.lg),
                    const TextField(
                      decoration: InputDecoration(
                        labelText: 'Con error',
                        errorText: 'Campo obligatorio',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: DotarSpacing.lg),
                    Row(
                      children: [
                        Switch(
                          value: _switch,
                          onChanged: (v) => setState(() => _switch = v),
                        ),
                        Checkbox(
                          value: _check,
                          onChanged: (v) => setState(() => _check = v!),
                        ),
                        FilterChip(
                          label: const Text('Filtro'),
                          selected: _chip,
                          onSelected: (v) => setState(() => _chip = v),
                        ),
                        const SizedBox(width: DotarSpacing.sm),
                        const Chip(label: Text('Etiqueta')),
                      ],
                    ),
                    Slider(
                      value: _slider,
                      onChanged: (v) => setState(() => _slider = v),
                    ),
                    const LinearProgressIndicator(value: 0.4),
                    const SizedBox(height: DotarSpacing.xl),
                    Card(
                      child: Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: scheme.primary,
                              foregroundColor: scheme.onPrimary,
                              child: const Text('JP'),
                            ),
                            title: const Text('Juan Pérez'),
                            subtitle: const Text('Pedido #1024 · Pendiente'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                          ),
                          const Divider(height: 1),
                          const ListTile(
                            leading: Icon(Icons.local_shipping_rounded),
                            title: Text('Entrega programada'),
                            subtitle: Text('Mañana, 9 a 12 h'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: DotarSpacing.xl),
                    AlertDialog(
                      title: const Text('¿Eliminar el pedido?'),
                      content: const Text('Esta acción no se puede deshacer.'),
                      actions: [
                        TextButton(
                          onPressed: () {},
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () {},
                          style: FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          ),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: DotarSpacing.xl),
                    Material(
                      color: scheme.inverseSurface,
                      borderRadius: BorderRadius.circular(DotarSpacing.xxs),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DotarSpacing.xl,
                          vertical: DotarSpacing.lg,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Pedido guardado (así se ve un SnackBar)',
                                style: text.bodyMedium?.copyWith(
                                  color: scheme.onInverseSurface,
                                ),
                              ),
                            ),
                            Text(
                              'DESHACER',
                              style: text.labelLarge?.copyWith(
                                color: scheme.inversePrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The scheme's main roles as swatches with their names and values.
class _Roles extends StatelessWidget {
  const _Roles({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final roles = <(String, Color, Color)>[
      ('primary', scheme.primary, scheme.onPrimary),
      ('primaryContainer', scheme.primaryContainer, scheme.onPrimaryContainer),
      ('secondary', scheme.secondary, scheme.onSecondary),
      ('tertiary', scheme.tertiary, scheme.onTertiary),
      ('surface', scheme.surface, scheme.onSurface),
      ('surfaceContainer', scheme.surfaceContainer, scheme.onSurface),
      ('outline', scheme.outline, scheme.surface),
      ('error', scheme.error, scheme.onError),
    ];
    return Wrap(
      spacing: DotarSpacing.sm,
      runSpacing: DotarSpacing.sm,
      children: [
        for (final (name, color, on) in roles)
          Container(
            width: 120,
            padding: const EdgeInsets.all(DotarSpacing.sm),
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: scheme.outlineVariant),
              borderRadius: BorderRadius.circular(DotarSpacing.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: on,
                    fontSize: DotarTypography.micro,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  hex(color),
                  style: TextStyle(color: on, fontSize: DotarTypography.micro),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

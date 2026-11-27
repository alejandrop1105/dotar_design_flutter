import 'package:dotar_menu/dotar_menu.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

import 'section.dart';

String _px(double value) => '${value.toStringAsFixed(0)} px';

/// The menu, which this preview is navigated with, and the shell's defaults.
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final defaults = <(String, String)>[
      ('duration', '${DotarMotion.menuToggle.inMilliseconds} ms'),
      ('curve', 'easeInOut'),
      ('slide', _px(DotarShell.slide)),
      ('lift', _px(DotarShell.lift)),
      ('scale', '${DotarShell.scale}'),
      ('rotation', '${DotarShell.rotation} rad'),
      ('borderRadius', _px(DotarRadii.shell)),
    ];
    return ListView(
      padding: const EdgeInsets.all(DotarSpacing.xxl),
      children: [
        Section(
          title: 'Menú lateral',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Esta vista previa se navega con el propio menú: el botón de '
                'la barra lo abre, y el interruptor de modo cambia entre los '
                'temas claro y oscuro. El menú es oscuro en los dos modos.',
              ),
              const SizedBox(height: DotarSpacing.xl),
              FilledButton.icon(
                onPressed: () => DotarMenuController.of(context).open(),
                icon: const Icon(Icons.menu_open_rounded),
                label: const Text('Abrir el menú'),
              ),
            ],
          ),
        ),
        Section(
          title: 'Valores por defecto del shell',
          child: Column(
            children: [
              for (final (name, value) in defaults)
                ListTile(dense: true, title: Text(name), trailing: Text(value)),
            ],
          ),
        ),
      ],
    );
  }
}

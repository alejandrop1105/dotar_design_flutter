import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';

import 'section.dart';

/// Every [DotarBottomBarStyle], each in a phone-sized frame that works: tap
/// its tabs to see it move.
class BottomBarPage extends StatelessWidget {
  const BottomBarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(DotarSpacing.xxl),
      children: [
        Section(
          title: 'Barra inferior',
          child: Wrap(
            spacing: DotarSpacing.xxl,
            runSpacing: DotarSpacing.xxl,
            children: [
              _Phone(
                title: 'Curva, como DEAM-Resto',
                subtitle: 'DotarBottomBarStyle.curved',
                style: DotarBottomBarStyle.curved,
                items: const [
                  DotarBottomBarItem(
                    icon: Icons.grid_view_rounded,
                    label: 'MESAS',
                  ),
                  DotarBottomBarItem(
                    icon: Icons.restaurant_menu_rounded,
                    label: 'MENÚ',
                  ),
                  DotarBottomBarItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'PEDIDOS',
                  ),
                ],
              ),
              _Phone(
                title: 'Píldora, como InvoiceLens',
                subtitle: 'DotarBottomBarStyle.pill',
                style: DotarBottomBarStyle.pill,
                items: const [
                  DotarBottomBarItem(
                    icon: Icons.home_outlined,
                    label: 'Inicio',
                  ),
                  DotarBottomBarItem(
                    icon: Icons.schedule_rounded,
                    label: 'Historial',
                  ),
                  DotarBottomBarItem(
                    icon: Icons.cloud_upload_outlined,
                    label: 'Cola',
                  ),
                  DotarBottomBarItem(
                    icon: Icons.tune_rounded,
                    label: 'Ajustes',
                  ),
                ],
                action: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Phone extends StatefulWidget {
  const _Phone({
    required this.title,
    required this.subtitle,
    required this.style,
    required this.items,
    this.action = false,
  });

  final String title;
  final String subtitle;
  final DotarBottomBarStyle style;
  final List<DotarBottomBarItem> items;
  final bool action;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  var _index = 0;
  var _actions = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: text.titleMedium),
        Text(widget.subtitle, style: text.labelSmall),
        const SizedBox(height: DotarSpacing.lg),
        Container(
          width: 390,
          height: 640,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline, width: DotarSpacing.xs),
            borderRadius: BorderRadius.circular(DotarRadii.shell),
          ),
          child: Scaffold(
            // The curved bar is transparent behind its curve: the page shows
            // through, as in DEAM-Resto.
            extendBody: true,
            body: ListView(
              padding: const EdgeInsets.all(DotarSpacing.xl),
              children: [
                Text(widget.items[_index].label, style: text.headlineSmall),
                if (_actions > 0)
                  Text('Acción central: $_actions', style: text.labelMedium),
                const SizedBox(height: DotarSpacing.lg),
                for (var i = 1; i <= 8; i++)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(child: Text('$i')),
                      title: Text('Elemento $i'),
                      subtitle: const Text('Contenido de ejemplo'),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: DotarBottomBar(
              style: widget.style,
              items: widget.items,
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              action: widget.action
                  ? DotarBottomBarAction(
                      icon: Icons.add_rounded,
                      label: 'Nueva carga',
                      onPressed: () => setState(() => _actions++),
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

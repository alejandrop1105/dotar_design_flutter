import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:dotar_widgets/dotar_widgets.dart';
import 'package:flutter/material.dart';

import 'section.dart';

/// [DotarAnimatedNumber]: a total that counts to each new value, free and
/// held to 3 cm.
class NumbersPage extends StatefulWidget {
  const NumbersPage({super.key});

  @override
  State<NumbersPage> createState() => _NumbersPageState();
}

class _NumbersPageState extends State<NumbersPage> {
  var _total = 1250.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final style = text.displaySmall?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w700,
    );
    return ListView(
      padding: const EdgeInsets.all(DotarSpacing.xxl),
      children: [
        Section(
          title: 'Número animado, como los totales de DEAM-Resto',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total', style: text.labelLarge),
              DotarAnimatedNumber(value: _total, prefix: r'$ ', style: style),
              const SizedBox(height: DotarSpacing.xxl),
              Text('Total, como máximo 3 cm de ancho', style: text.labelLarge),
              Container(
                width: 3 * DotarSizes.perCentimeter,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: DotarAnimatedNumber(
                  value: _total,
                  prefix: r'$ ',
                  style: style,
                  maxWidth: 3 * DotarSizes.perCentimeter,
                ),
              ),
              const SizedBox(height: DotarSpacing.xxl),
              Wrap(
                spacing: DotarSpacing.sm,
                runSpacing: DotarSpacing.sm,
                children: [
                  for (final amount in [150.0, 3500.0, 98000.0])
                    FilledButton(
                      onPressed: () => setState(() => _total += amount),
                      child: Text('Agregar \$ ${amount.toStringAsFixed(0)}'),
                    ),
                  OutlinedButton(
                    onPressed: () => setState(() => _total = 0),
                    child: const Text('Vaciar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

/// A titled block of a preview page.
class Section extends StatelessWidget {
  const Section({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DotarSpacing.gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: DotarSpacing.xl),
          child,
        ],
      ),
    );
  }
}

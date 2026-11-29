import 'package:flutter/material.dart';

/// Caption over a block of a screen, in capitals: «КАТЕГОРИИ».
class SectionLabel extends StatelessWidget {
  const new(this.text, {this.padding = EdgeInsets.zero, super.key});

  final String text;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: padding,
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

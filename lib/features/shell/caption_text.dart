import 'package:flutter/material.dart';

/// Small upper-case caption over a block: «ЦЕЛЬ ДНЯ», «КАРТОЧКА».
class CaptionText extends StatelessWidget {
  const new(this.text, {super.key});

  /// The caption as written; it is shown in upper case.
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

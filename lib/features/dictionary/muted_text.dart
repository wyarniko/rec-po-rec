import 'package:flutter/material.dart';

/// Secondary text of a row: 13 points in `onSurfaceVariant`.
class MutedText extends StatelessWidget {
  const new(this.text, {this.fontSize = 13, super.key});

  final String text;

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: fontSize,
        height: 1.4,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

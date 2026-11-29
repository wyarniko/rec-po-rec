import 'package:flutter/material.dart';

/// One step of an explanation: a number in a tinted circle, a bold title
/// and a line under it. «1 · Отбор · Смотрите новые слова…»
class NumberedStep extends StatelessWidget {
  const new({
    required this.number,
    required this.title,
    required this.text,
    super.key,
  });

  final int number;

  final String title;

  final String text;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          _Number(number),
          Expanded(
            child: _Texts(title: title, text: text),
          ),
        ],
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const new({required this.title, required this.text});

  final String title;

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Number extends StatelessWidget {
  const new(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: 32,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

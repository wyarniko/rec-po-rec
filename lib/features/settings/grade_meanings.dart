import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// What «знаю» and «не знаю» mean in each phase, laid out by side: the
/// left column is what a swipe to the left or the left button does.
class GradeMeanings extends StatelessWidget {
  const new({required this.inverted, super.key});

  /// Phase, «знаю», «не знаю».
  static const meanings = [
    ('Отбор', 'Уже знаю', 'Начать учить'),
    ('Заучивание', 'Запомнил', 'Показать ещё'),
    ('Повторение', 'Вспомнил', 'Не вспомнил'),
  ];

  /// «Знаю» is to the right.
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final (phase, know, dontKnow) in meanings)
          _MeaningRow(
            phase: phase,
            know: know,
            dontKnow: dontKnow,
            inverted: inverted,
          ),
      ],
    );
  }
}

class _MeaningRow extends StatelessWidget {
  const new({
    required this.phase,
    required this.know,
    required this.dontKnow,
    required this.inverted,
  });

  final String phase;

  final String know;

  final String dontKnow;

  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final knowSide = _Side(know, color: palette.know, left: !inverted);
    final dontKnowSide = _Side(
      dontKnow,
      color: palette.dontKnow,
      left: inverted,
    );

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Text(
            phase,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(child: inverted ? dontKnowSide : knowSide),
              Expanded(child: inverted ? knowSide : dontKnowSide),
            ],
          ),
        ],
      ),
    );
  }
}

/// «← Уже знаю» on the left, «Начать учить →» on the right.
class _Side extends StatelessWidget {
  const new(this.label, {required this.color, required this.left});

  final String label;

  final Color color;

  final bool left;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: color, fontWeight: FontWeight.w600);

    return Text(
      left ? '← $label' : '$label →',
      textAlign: left ? TextAlign.start : TextAlign.end,
      style: style,
    );
  }
}

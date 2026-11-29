import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Colored dot of a word state: hollow for a new word, plum on review,
/// green when mastered, the «не знаю» color while learning.
class WordStateDot extends StatelessWidget {
  const new(this.state, {this.size = 8, super.key});

  final LearningState state;

  final double size;

  @override
  Widget build(BuildContext context) {
    final color = _color(Theme.of(context).colorScheme, AppPalette.of(context));
    final hollow = state == LearningState.newWord;

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: hollow ? null : color,
          border: hollow ? Border.all(color: color, width: 1.5) : null,
        ),
      ),
    );
  }

  Color _color(ColorScheme scheme, AppPalette palette) => {
    LearningState.newWord: scheme.onSurfaceVariant,
    LearningState.familiar: scheme.outline,
    LearningState.learning: palette.dontKnow,
    LearningState.reviewing: scheme.primary,
    LearningState.mastered: palette.know,
  }[state]!;
}

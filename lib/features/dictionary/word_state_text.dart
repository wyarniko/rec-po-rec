import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';

/// The state of a word as its icon and name in the color of the state,
/// with no border or fill: a status, not a button.
class WordStateText extends StatelessWidget {
  const new(this.state, {super.key});

  final LearningState state;

  @override
  Widget build(BuildContext context) {
    final color = WordStateColors.of(context).foregroundOf(state);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(WordStateLabels.iconOf(state), size: 16, color: color),
        Text(
          WordStateLabels.of(state),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

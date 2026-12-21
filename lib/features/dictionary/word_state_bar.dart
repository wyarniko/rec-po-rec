import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// A thin bar of words by state, from mastered to new. The numbers stand
/// beside it as text, so a screen reader skips the bar.
class WordStateBar extends StatelessWidget {
  const new(this.counts, {this.height = 8, super.key});

  /// States in the order of the bar: what is learned comes first.
  static const List<LearningState> order = [
    LearningState.mastered,
    LearningState.reviewing,
    LearningState.learning,
    LearningState.familiar,
    LearningState.newWord,
  ];

  final WordStateCounts counts;

  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(height / 2)),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 2,
            children: [
              for (final state in order)
                if (counts[state] > 0)
                  Expanded(
                    flex: counts[state],
                    child: ColoredBox(color: _colorOf(context, state)),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  /// New words are the empty part of the bar.
  static Color _colorOf(BuildContext context, LearningState state) =>
      state == LearningState.newWord
      ? AppPalette.of(context).outline
      : WordStateColors.of(context).foregroundOf(state);
}

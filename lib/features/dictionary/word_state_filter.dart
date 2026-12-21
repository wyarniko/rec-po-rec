import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/filter_pill.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// «Все 48», «Новые 30», «Заучиваются 6»…: which words of a list are
/// shown. States without words are left out, except the chosen one.
class WordStateFilter extends StatelessWidget {
  const new({
    required this.counts,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final WordStateCounts counts;

  /// `null` for all words.
  final LearningState? selected;

  final ValueChanged<LearningState?> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterPillRow(
      children: [
        FilterPill(
          label: 'Все ${counts.total}',
          selected: selected == null,
          onSelected: () => onSelected(null),
        ),
        for (final state in LearningState.values)
          if (counts[state] > 0 || state == selected)
            FilterPill(
              label: '${WordStateLabels.pluralOf(state)} ${counts[state]}',
              icon: WordStateLabels.iconOf(state),
              iconColor: WordStateColors.of(context).foregroundOf(state),
              selected: state == selected,
              onSelected: () => onSelected(state),
            ),
      ],
    );
  }
}

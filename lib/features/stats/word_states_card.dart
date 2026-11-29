import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/stats/learning_state_label.dart';
import 'package:rec_po_rec/features/stats/stats_card_title.dart';
import 'package:rec_po_rec/features/stats/word_state_color.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';
import 'package:rec_po_rec/features/stats/word_state_icon.dart';

/// «Слова»: words by state as a stacked bar and a legend with numbers.
class WordStatesCard extends StatelessWidget {
  const new({required this.counts, super.key});

  final WordStateCounts counts;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          StatsCardTitle('Слова', trailing: Text('всего ${counts.total}')),
          _StackedBar(counts),
          _Legend(counts),
        ],
      ),
    );
  }
}

class _StackedBar extends StatelessWidget {
  const new(this.counts);

  final WordStateCounts counts;

  @override
  Widget build(BuildContext context) {
    final label = [
      for (final state in LearningState.values)
        '${state.label} ${counts[state]}',
    ].join(', ');
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: label,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: SizedBox(
          height: 16,
          child: ColoredBox(
            // Gaps between parts show the card; an empty bar is a track.
            color: counts.total == 0
                ? scheme.outlineVariant
                : scheme.surfaceContainerLowest,
            child: _BarParts(counts),
          ),
        ),
      ),
    );
  }
}

/// A part per state with words, as wide as its share.
class _BarParts extends StatelessWidget {
  const new(this.counts);

  final WordStateCounts counts;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        for (final state in LearningState.values)
          if (counts[state] > 0)
            Expanded(
              flex: counts[state],
              child: ColoredBox(color: wordStateColor(context, state)),
            ),
      ],
    );
  }
}

/// Two columns of «icon, state, number».
class _Legend extends StatelessWidget {
  const new(this.counts);

  final WordStateCounts counts;

  @override
  Widget build(BuildContext context) {
    const states = LearningState.values;

    return Column(
      spacing: 6,
      children: [
        for (var index = 0; index < states.length; index += 2)
          Row(
            spacing: 16,
            children: [
              Expanded(
                child: _LegendItem(states[index], counts[states[index]]),
              ),
              Expanded(
                child: index + 1 < states.length
                    ? _LegendItem(states[index + 1], counts[states[index + 1]])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
      ],
    );
  }
}

/// The state's icon on its container, its name and the number of words.
class _LegendItem extends StatelessWidget {
  const new(this.state, this.count);

  final LearningState state;

  final int count;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return Row(
      spacing: 8,
      children: [
        _StateIcon(state),
        Expanded(child: Text(state.label, style: style)),
        Text('$count', style: style?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _StateIcon extends StatelessWidget {
  const new(this.state);

  final LearningState state;

  @override
  Widget build(BuildContext context) {
    final colors = WordStateColors.of(context);

    return SizedBox.square(
      dimension: 24,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.containerOf(state),
          borderRadius: const BorderRadius.all(Radius.circular(6)),
        ),
        child: Icon(
          wordStateIcon(state),
          size: 16,
          color: colors.foregroundOf(state),
        ),
      ),
    );
  }
}

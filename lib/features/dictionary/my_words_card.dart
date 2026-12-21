import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/word_state_bar.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// «Мои слова»: how many words are being memorized, on review and mastered.
/// Every number opens the list of its words, the title opens all of them.
class MyWordsCard extends StatelessWidget {
  const new({super.key});

  static const List<LearningState> _studied = [
    LearningState.learning,
    LearningState.reviewing,
    LearningState.mastered,
  ];

  static const List<LearningState> _rest = [
    LearningState.familiar,
    LearningState.newWord,
  ];

  @override
  Widget build(BuildContext context) {
    final counts = WordStateCounts.fromStore(AppStoreScope.of(context));

    return RoundedPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Title(total: counts.total),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: WordStateBar(counts, height: 10),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _tiles(counts),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
            child: Wrap(
              children: [
                for (final state in _rest) _StateLink(state, counts[state]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The three states of study side by side, equally tall.
  static Widget _tiles(WordStateCounts counts) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final state in _studied)
          Expanded(child: _StateTile(state, counts[state])),
      ],
    ),
  );
}

/// «Мои слова» and «Все 1047 ›».
class _Title extends StatelessWidget {
  const new({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () => openAllWords(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Мои слова',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              MutedText('Все $total', fontSize: 14),
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// The number of words in a state on its tint, with the icon and name.
class _StateTile extends StatelessWidget {
  const new(this.state, this.count);

  final LearningState state;

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = WordStateColors.of(context);

    return Material(
      color: colors.containerOf(state),
      clipBehavior: Clip.antiAlias,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      child: Semantics(
        button: true,
        label: '${WordStateLabels.verbOf(state)}: $count',
        excludeSemantics: true,
        onTap: () => openAllWords(context, state: state),
        child: InkWell(
          onTap: () => openAllWords(context, state: state),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: _TileContent(
              state: state,
              count: count,
              color: colors.foregroundOf(state),
            ),
          ),
        ),
      ),
    );
  }
}

class _TileContent extends StatelessWidget {
  const new({required this.state, required this.count, required this.color});

  final LearningState state;

  final int count;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          '$count',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
        // The three names share the width of a phone: they shrink rather
        // than break in the middle of a word.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 5,
            children: [
              Icon(WordStateLabels.iconOf(state), size: 15, color: color),
              Text(
                WordStateLabels.verbOf(state),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// «Знакомые · 40»: a state outside of study.
class _StateLink extends StatelessWidget {
  const new(this.state, this.count);

  final LearningState state;

  final int count;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => openAllWords(context, state: state),
      style: TextButton.styleFrom(
        foregroundColor: WordStateColors.of(context).foregroundOf(state),
        minimumSize: const Size(48, 48),
      ),
      child: Text('${WordStateLabels.pluralOf(state)} · $count'),
    );
  }
}

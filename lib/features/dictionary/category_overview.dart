import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/category_learn_toggle.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/word_state_bar.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// Top of a category: how many words are in each state, whether it is
/// studied, and «Пролистать».
class CategoryOverview extends StatelessWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final words = store.catalog.wordsIn(category.id);
    final counts = WordStateCounts.of(store, words);

    return RoundedPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            RussianPlural.words(words.length),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          WordStateBar(counts, height: 10),
          _Legend(counts: counts),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              CategoryLearnToggle(category: category),
              OutlinedButton.icon(
                onPressed: () =>
                    openBrowseSetup(context, categoryIds: {category.id}),
                style: CategoryLearnToggle.buttonStyle,
                icon: const Icon(Icons.style_outlined, size: 18),
                label: const Text('Пролистать'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// «6 освоено» with the icon of the state, for every state with words.
class _Legend extends StatelessWidget {
  const new({required this.counts});

  final WordStateCounts counts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final state in WordStateBar.order)
          if (counts[state] > 0) _LegendItem(state, counts[state]),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const new(this.state, this.count);

  final LearningState state;

  final int count;

  @override
  Widget build(BuildContext context) {
    final color = WordStateColors.of(context).foregroundOf(state);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        Icon(WordStateLabels.iconOf(state), size: 16, color: color),
        Text(
          '${WordStateLabels.pluralOf(state)}: $count',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

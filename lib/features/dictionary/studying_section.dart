import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/category_row.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/divided_rows.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/new_words_left.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/dictionary/word_state_bar.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// «Учу сейчас»: the categories chosen for study with their words by state,
/// how long the new words last, and «Изменить», which opens «Что учить».
class StudyingSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final chosen = _chosen(store);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(canChange: chosen.isNotEmpty),
        if (chosen.isEmpty)
          const _NothingChosen()
        else ...[
          RoundedPanel(
            child: DividedRows(
              children: [
                for (final category in chosen) _StudyingTile(category),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: MutedText(_note(store)),
          ),
        ],
      ],
    );
  }

  static List<Category> _chosen(AppStore store) => [
    for (final category in store.catalog.categories)
      if (store.settings.selectedCategoryIds.contains(category.id)) category,
  ];

  static String _note(AppStore store) => NewWordsLeft.note(
    store.newWordsIn(store.settings.selectedCategoryIds),
    store.settings.dailyGoal,
  );
}

class _Heading extends StatelessWidget {
  const new({required this.canChange});

  final bool canChange;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          const Expanded(
            child: SectionLabel(
              'Учу сейчас',
              padding: EdgeInsetsDirectional.only(start: 4),
            ),
          ),
          if (canChange)
            TextButton(
              onPressed: () => openPickCategories(context),
              child: const Text('Изменить'),
            ),
        ],
      ),
    );
  }
}

/// «45 слов · новых осталось 3» over the bar of states.
class _StudyingTile extends StatelessWidget {
  const new(this.category);

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final counts = WordStateCounts.of(
      store,
      store.catalog.wordsIn(category.id),
    );

    return CategoryRow(
      category: category,
      subtitle: _subtitle(counts),
      bar: counts.total == 0 ? null : WordStateBar(counts, height: 5),
    );
  }

  static String _subtitle(WordStateCounts counts) {
    final words = RussianPlural.words(counts.total);
    final fresh = counts[LearningState.newWord];

    return fresh == 0
        ? '$words · новых не осталось'
        : '$words · новых осталось $fresh';
  }
}

/// No category is chosen: new words do not come until one is.
class _NothingChosen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const MutedText(
            'Категории не выбраны, поэтому новые слова не приходят.',
            fontSize: 14,
          ),
          OutlinedButton(
            onPressed: () => openPickCategories(context),
            child: const Text('Выбрать категории'),
          ),
        ],
      ),
    );
  }
}

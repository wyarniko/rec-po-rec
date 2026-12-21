import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';
import 'package:rec_po_rec/features/dictionary/category_row.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/shell/progress_bar.dart';

/// A row of the category list: the title, «70 слов · запомнено 18» with a
/// bar of the share of remembered words, and «✓ Учу» for a category chosen
/// for study. A built-in category without words yet says «скоро». A tap
/// opens the words; the choice for study is made in «Что учить» or on the
/// screen of the category.
class CategoryTile extends StatelessWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final words = store.catalog.wordsIn(category.id);
    final memorized = store.memorizedCount(words);

    return CategoryRow(
      category: category,
      icon: category.isOwn ? _iconOf(category) : null,
      subtitle: _subtitle(store, words, memorized),
      bar: memorized == 0 ? null : _ShareBar(share: memorized / words.length),
      trailing: store.settings.selectedCategoryIds.contains(category.id)
          ? const _StudyingMark()
          : null,
    );
  }

  static IconData _iconOf(Category category) => category.isCustom
      ? CategoryIcons.of(category.iconName)
      : Icons.person_outline;

  /// «70 слов · запомнено 18», «40 слов · новые», or «скоро» for a built-in
  /// category without words yet.
  String _subtitle(AppStore store, List<Word> words, int memorized) {
    final count = RussianPlural.words(words.length);
    if (words.isEmpty) return category.isOwn ? count : 'скоро';
    final untouched = words.every(
      (word) => store.stateOf(word.id) == LearningState.newWord,
    );

    return untouched ? '$count · новые' : '$count · запомнено $memorized';
  }
}

/// «✓ Учу»: a status, not a button.
class _StudyingMark extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(Icons.check, size: 18, color: color),
        Text(
          'Учу',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Bar of the share of remembered words; the line above already says it to
/// a screen reader.
class _ShareBar extends StatelessWidget {
  const new({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: ProgressBar(value: share, height: 4));
}

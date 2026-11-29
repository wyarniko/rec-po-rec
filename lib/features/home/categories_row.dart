import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/home/home_row.dart';
import 'package:rec_po_rec/features/shell/category_word_count.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Учу из категорий · 52 новых» with the titles of the selected
/// categories; a tap opens the «Словарь» tab, where they are chosen.
class CategoriesRow extends StatelessWidget {
  const new({
    required this.newWords,
    required this.onTap,
    this.countAll = false,
    super.key,
  });

  /// New words left in the selected categories.
  final int newWords;

  final VoidCallback? onTap;

  /// Counts all words of the categories, «· 100 слов», instead of the new
  /// ones: on the first day every word is new.
  final bool countAll;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final ids = store.settings.selectedCategoryIds;
    final titles = [
      for (final category in store.catalog.categories)
        if (ids.contains(category.id)) category.title,
    ];
    if (titles.isEmpty) {
      return HomeRow(
        icon: Icons.menu_book_outlined,
        title: 'Категории не выбраны',
        subtitle: 'Новые слова придут из категорий, которые вы выберете',
        onTap: onTap,
      );
    }
    final count = countAll
        ? wordsText(wordCountIn(store.catalog, ids))
        : '$newWords ${plural(newWords, 'новое', 'новых', 'новых')}';

    return HomeRow(
      icon: Icons.menu_book_outlined,
      title: 'Учу из категорий · $count',
      subtitle: titles.join(', '),
      onTap: onTap,
    );
  }
}

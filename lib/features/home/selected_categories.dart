import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/category_word_count.dart';

/// «Учу из категорий»: chips of the selected categories, «Изменить», and
/// how many of their words are still new.
class SelectedCategories extends StatelessWidget {
  const new({required this.newWords, this.onChange, super.key});

  /// New words left in the selected categories.
  final int newWords;

  /// «Изменить»: opens the «Словарь» tab.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = AppStoreScope.of(context);
    final ids = store.settings.selectedCategoryIds;
    final titles = [
      for (final category in store.catalog.categories)
        if (ids.contains(category.id)) category.title,
    ];
    final total = wordCountIn(store.catalog, ids);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _Header(count: titles.length, onChange: onChange),
        if (titles.isNotEmpty) _Chips(titles),
        Text(
          titles.isEmpty
              ? 'Категории не выбраны — новые слова не придут.'
              : 'Новых слов в них осталось: $newWords из $total',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.count, required this.onChange});

  final int count;

  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: CaptionText('Учу из категорий · $count')),
        TextButton(onPressed: onChange, child: const Text('Изменить')),
      ],
    );
  }
}

/// One row of chips that scrolls sideways.
class _Chips extends StatelessWidget {
  const new(this.titles);

  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [for (final title in titles) _CategoryChip(title)],
      ),
    );
  }
}

/// A selected category: a check mark and the title on `primary`.
class _CategoryChip extends StatelessWidget {
  const new(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onPrimary = theme.colorScheme.onPrimary;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(Icons.check, size: 16, color: onPrimary),
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: onPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

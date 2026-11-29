import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/onboarding/onboarding_step_layout.dart';
import 'package:rec_po_rec/features/shell/category_word_count.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Onboarding step 2: the categories new words come from, from simple to
/// hard, with the number of words in each. A category without words yet
/// is marked «скоро» and cannot be ticked.
class CategoriesStep extends StatelessWidget {
  const new({
    required this.selected,
    required this.onToggle,
    required this.onNext,
    super.key,
  });

  /// Ids of the ticked categories.
  final Set<String> selected;

  /// Ticks or unticks the category with this id.
  final ValueChanged<String> onToggle;

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = AppStoreScope.of(context).catalog;
    final count = wordCountIn(catalog, selected);

    return OnboardingStepLayout(
      title: 'С чего начнём?',
      message:
          'Категории идут от простого к сложному. '
          'Новые слова будут приходить только из отмеченных.',
      buttonLabel: count == 0 ? 'Дальше' : 'Дальше · ${wordsText(count)}',
      onPressed: count == 0 ? null : onNext,
      children: [
        _CategoryList(
          categories: builtInCategories(catalog),
          wordCount: catalog.wordCount,
          selected: selected,
          onToggle: onToggle,
        ),
        Text(
          'Весь словарь — ${wordsText(catalog.words.length)}. Набор '
          'категорий можно поменять в любой момент в «Словаре».',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _CategoryList extends StatelessWidget {
  const new({
    required this.categories,
    required this.wordCount,
    required this.selected,
    required this.onToggle,
  });

  final List<Category> categories;

  final int Function(String categoryId) wordCount;

  final Set<String> selected;

  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Panel(
      bordered: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, category) in categories.indexed) ...[
            if (index > 0) const Divider(),
            _CategoryTile(
              category: category,
              wordCount: wordCount(category.id),
              checked: selected.contains(category.id),
              onToggle: onToggle,
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const new({
    required this.category,
    required this.wordCount,
    required this.checked,
    required this.onToggle,
  });

  final Category category;

  final int wordCount;

  final bool checked;

  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = wordCount == 0;

    return CheckboxListTile(
      value: checked && !empty,
      onChanged: empty ? null : _toggle,
      controlAffinity: ListTileControlAffinity.leading,
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      title: Text(
        category.title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: checked ? FontWeight.w600 : FontWeight.w500,
          color: empty ? theme.colorScheme.onSurfaceVariant : null,
        ),
      ),
      secondary: Text(
        empty ? 'скоро' : wordsText(wordCount),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  void _toggle(bool? value) => onToggle(category.id);
}

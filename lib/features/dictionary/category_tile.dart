import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// A row of the category list: title, number of words, a bar of the share
/// of remembered words and the «учить» checkbox. A tap opens the words, a
/// long press the category menu.
class CategoryTile extends StatelessWidget {
  const new({required this.category, this.indented = false, super.key});

  final Category category;

  /// The category is inside a group.
  final bool indented;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openCategoryWords(context, category.id),
      onLongPress: () => CategoryActions.showSheet(context, category),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: indented ? 32 : 16),
          child: Row(
            spacing: 12,
            children: [
              if (category.isCustom)
                Icon(
                  CategoryIcons.of(category.iconName),
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              Expanded(
                child: _Summary(category: category, indented: indented),
              ),
              _LearnBox(category: category),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Учить»: whether new words of the category come to selection.
class _LearnBox extends StatelessWidget {
  const new({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);

    return SizedBox.square(
      dimension: 48,
      child: Checkbox(
        value: store.settings.selectedCategoryIds.contains(category.id),
        semanticLabel: 'Учить: ${category.title}',
        onChanged: (value) =>
            store.setCategorySelected(category.id, selected: value ?? false),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const new({required this.category, required this.indented});

  final Category category;

  final bool indented;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final words = store.catalog.wordsIn(category.id);
    final share = words.isEmpty
        ? 0.0
        : store.memorizedCount(words) / words.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 5,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                category.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: indented ? FontWeight.w500 : FontWeight.w600,
                ),
              ),
            ),
            MutedText(RussianPlural.words(words.length)),
          ],
        ),
        _ShareBar(share: share),
      ],
    );
  }
}

/// Thin bar of the share of remembered words.
class _ShareBar extends StatelessWidget {
  const new({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(2)),
      child: LinearProgressIndicator(
        value: share,
        minHeight: 4,
        color: Theme.of(context).colorScheme.primary,
        backgroundColor: AppPalette.of(context).surface2,
        semanticsLabel: 'Запомнено',
        semanticsValue: '${(share * 100).round()} %',
      ),
    );
  }
}

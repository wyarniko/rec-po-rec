import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';
import 'package:rec_po_rec/features/dictionary/category_learn_toggle.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// A row of the category list: the title, «70 слов» — or «18 из 70» with a
/// bar once words of a category being learned are remembered — and the
/// button that starts or stops learning it. A built-in category without
/// words yet says «скоро» instead. A tap opens the words, a long press the
/// category menu.
class CategoryTile extends StatelessWidget {
  const new({required this.category, this.indented = false, super.key});

  final Category category;

  /// The category is inside a group.
  final bool indented;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final words = store.catalog.wordsIn(category.id);

    return InkWell(
      onTap: () => openCategoryWords(context, category.id),
      onLongPress: () => CategoryActions.showSheet(context, category),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(indented ? 32 : 16, 8, 12, 8),
          child: Row(
            spacing: 12,
            children: [
              if (category.isCustom) _CustomIcon(category: category),
              Expanded(
                child: _Summary(category: category, words: words),
              ),
              if (_canChoose(store, words))
                CategoryLearnToggle(category: category),
            ],
          ),
        ),
      ),
    );
  }

  /// An empty built-in category cannot be chosen until it has words, unless
  /// it already is.
  bool _canChoose(AppStore store, List<Word> words) =>
      words.isNotEmpty ||
      _isOwn(category) ||
      store.settings.selectedCategoryIds.contains(category.id);
}

class _CustomIcon extends StatelessWidget {
  const new({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return Icon(
      CategoryIcons.of(category.iconName),
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }
}

/// The title and what the category holds, with the bar once some of its
/// words are remembered.
class _Summary extends StatelessWidget {
  const new({required this.category, required this.words});

  final Category category;

  final List<Word> words;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final learned = store.settings.selectedCategoryIds.contains(category.id);
    final memorized = learned ? store.memorizedCount(words) : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          category.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        if (memorized > 0) ...[
          Semantics(
            label: 'Запомнено $memorized из ${words.length}',
            excludeSemantics: true,
            child: MutedText('$memorized из ${words.length}'),
          ),
          _ShareBar(share: memorized / words.length),
        ] else
          MutedText(_size),
      ],
    );
  }

  /// «70 слов», or «скоро» for a built-in category without words yet.
  String get _size => words.isEmpty && !_isOwn(category)
      ? 'скоро'
      : RussianPlural.words(words.length);
}

/// Short bar of the share of remembered words; the line above already
/// says it to a screen reader.
class _ShareBar extends StatelessWidget {
  const new({required this.share});

  final double share;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: SizedBox(
          width: 120,
          child: ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(2)),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 4,
              color: Theme.of(context).colorScheme.primary,
              backgroundColor: AppPalette.of(context).surface2,
            ),
          ),
        ),
      ),
    );
  }
}

/// Own categories and «Свои слова»: the person fills them.
bool _isOwn(Category category) =>
    category.isCustom || category.id == Category.customWordsId;

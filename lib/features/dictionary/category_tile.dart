import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';
import 'package:rec_po_rec/features/dictionary/category_learn_toggle.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// A row of the category list: the title, «70 слов · запомнено 18» with a
/// bar of the share of remembered words, and «+ Учить / ✓ Учу». A built-in
/// category without words yet says «скоро» instead. A tap opens the words,
/// a long press the category menu.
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

/// The title, what the category holds and the bar.
class _Summary extends StatelessWidget {
  const new({required this.category, required this.words});

  final Category category;

  final List<Word> words;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final memorized = store.memorizedCount(words);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          category.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        MutedText(_subtitle(store, memorized)),
        if (memorized > 0) _ShareBar(share: memorized / words.length),
      ],
    );
  }

  /// «70 слов · запомнено 18», «40 слов · новые», or «скоро» for a built-in
  /// category without words yet.
  String _subtitle(AppStore store, int memorized) {
    final count = RussianPlural.words(words.length);
    if (words.isEmpty) return _isOwn(category) ? count : 'скоро';
    final untouched = words.every(
      (word) => store.stateOf(word.id) == LearningState.newWord,
    );

    return untouched ? '$count · новые' : '$count · запомнено $memorized';
  }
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

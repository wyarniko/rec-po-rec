import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/search_match.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/highlighted_text.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/word_row.dart';

/// A word found by the search, with the matched part highlighted, its
/// first category and the «Ложный друг» mark. A tap opens the card.
class SearchResultTile extends StatelessWidget {
  const new({required this.match, this.showCategory = true, super.key});

  final SearchMatch match;

  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final word = match.word;

    return WordRow(
      word: word,
      onTap: () => openWordDetails(context, word.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          _SerbianLine(
            match: match,
            script: AppStoreScope.of(context).settings.script,
          ),
          HighlightedText(
            word.translation,
            range: match.field == SearchField.translation ? match.range : null,
            style: const TextStyle(fontSize: 14),
          ),
          _Notes(word: word, showCategory: showCategory),
        ],
      ),
    );
  }
}

/// The category of the word and «Ложный друг».
class _Notes extends StatelessWidget {
  const new({required this.word, required this.showCategory});

  final Word word;

  final bool showCategory;

  @override
  Widget build(BuildContext context) {
    final category = showCategory
        ? AppStoreScope.of(context).catalog
              .categoryById(word.categoryIds.firstOrNull ?? '')
        : null;
    if (category == null && !word.isFalseFriend) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (category != null) MutedText(category.title),
        if (word.isFalseFriend) const WordBadges(falseFriend: true),
      ],
    );
  }
}

/// The Serbian text in the chosen script; Latin and Cyrillic side by side
/// for «латиница и кириллица».
class _SerbianLine extends StatelessWidget {
  const new({required this.match, required this.script});

  final SearchMatch match;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final latin = match.word.serbian;
    final main = TextStyle(
      fontFamily: AppTheme.serbianFontFamily,
      fontSize: SerbianTextSize.body.mainSize,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    final second = script == ScriptMode.both
        ? main.copyWith(
            fontSize: SerbianTextSize.body.secondarySize,
            fontWeight: FontWeight.w400,
          )
        : main;

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        if (script != ScriptMode.cyrillicOnly)
          HighlightedText(latin, range: _latinRange, style: main),
        if (script != ScriptMode.latinOnly)
          HighlightedText(
            Transliterator.toCyrillic(latin),
            range: match.cyrillicRange,
            style: second.copyWith(color: _secondColor(scheme)),
          ),
      ],
    );
  }

  MatchRange? get _latinRange =>
      match.field == SearchField.serbian ? match.range : null;

  Color _secondColor(ColorScheme scheme) =>
      script == ScriptMode.both ? scheme.onSurfaceVariant : scheme.onSurface;
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/search_match.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/highlighted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/word_state_text.dart';

/// A word found by the search, with the matched part highlighted, the
/// «Ложный друг» mark and the state. A tap opens the card.
class SearchResultTile extends StatelessWidget {
  const new({required this.match, super.key});

  final SearchMatch match;

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      onTap: () => openWordDetails(context, match.word.id),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: _MatchText(match: match)),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

class _MatchText extends StatelessWidget {
  const new({required this.match});

  final SearchMatch match;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final word = match.word;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        _SerbianLine(match: match, script: store.settings.script),
        HighlightedText(
          word.translation,
          range: match.field == SearchField.translation ? match.range : null,
          style: const TextStyle(fontSize: 15),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (word.isFalseFriend) const WordBadges(falseFriend: true),
            WordStateText(store.stateOf(word.id)),
          ],
        ),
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
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    final second = script == ScriptMode.both
        ? main.copyWith(fontSize: 17, fontWeight: FontWeight.w400)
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

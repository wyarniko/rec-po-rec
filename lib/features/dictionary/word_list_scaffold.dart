import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/scroll_edge_fade.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/sliver_panel_list.dart';
import 'package:rec_po_rec/features/dictionary/word_groups.dart';
import 'package:rec_po_rec/features/dictionary/word_list_tile.dart';
import 'package:rec_po_rec/features/dictionary/word_list_toolbar.dart';
import 'package:rec_po_rec/features/dictionary/word_pick_bar.dart';
import 'package:rec_po_rec/features/dictionary/word_sort.dart';
import 'package:rec_po_rec/features/dictionary/word_state_filter.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// A screen with a list of [words]: a filter by state, their order, and
/// picking several of them at once by «Выбрать» or a long press. While
/// words are picked, the top bar counts them and the bottom bar holds what
/// can be done with them.
class WordListScaffold extends StatefulWidget {
  const new({
    required this.title,
    required this.words,
    this.header,
    this.actions = const [],
    this.addButton,
    this.initialState,
    this.onBrowse,
    super.key,
  });

  final String title;

  final List<Word> words;

  /// Over the filter: the overview of a category.
  final Widget? header;

  /// Buttons of the top bar.
  final List<Widget> actions;

  final Widget? addButton;

  /// The state chosen in the filter at the start.
  final LearningState? initialState;

  /// Opens «Пролистать» with words in the state chosen in the filter.
  final ValueChanged<LearningState?>? onBrowse;

  @override
  State<WordListScaffold> createState() => _WordListScaffoldState();
}

class _WordListScaffoldState extends State<WordListScaffold> {
  late LearningState? _filter = widget.initialState;

  /// The order the person chose; the usual one of the filter when `null`.
  WordSort? _sort;

  /// Ids of the picked words; `null` when words are not being picked.
  Set<String>? _picked;

  /// The last list ordered by the alphabet, and what it was made from.
  ({List<Word> from, bool cyrillic, List<Word> ordered})? _alphabet;

  List<WordSort> get _sorts => [
    WordSort.dictionary,
    WordSort.alphabet,
    if (_filter == LearningState.reviewing) WordSort.nextReview,
  ];

  WordSort get _order {
    final chosen = _sort;

    return chosen != null && _sorts.contains(chosen) ? chosen : _usualOrder;
  }

  WordSort get _usualOrder => _filter == LearningState.reviewing
      ? WordSort.nextReview
      : WordSort.dictionary;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final picked = _picked;
    final shown = _shown(store);

    return PopScope(
      canPop: picked == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stopPicking();
      },
      child: Scaffold(
        appBar: picked == null ? _titleBar() : _pickedBar(picked, shown),
        floatingActionButton: picked == null ? widget.addButton : null,
        bottomNavigationBar: picked == null
            ? null
            : WordPickBar(picked: picked, onDone: _stopPicking),
        body: ScrollEdgeFade(
          child: CustomScrollView(slivers: _slivers(store, shown)),
        ),
      ),
    );
  }

  PreferredSizeWidget _titleBar() => AppBar(
    leading: const ScreenBackButton(),
    title: Text(widget.title),
    actions: widget.actions,
  );

  PreferredSizeWidget _pickedBar(Set<String> picked, List<Word> shown) {
    final all = shown.every((word) => picked.contains(word.id));

    return AppBar(
      leading: const ScreenBackButton.close(tooltip: 'Закончить выбор'),
      // The number stays whole beside «Выбрать все» at a large font size.
      title: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          picked.isEmpty ? 'Выберите слова' : 'Выбрано ${picked.length}',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(
            () => _picked = all ? {} : {for (final word in shown) word.id},
          ),
          child: Text(all ? 'Снять выбор' : 'Выбрать все'),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  List<Widget> _slivers(AppStore store, List<Word> shown) => [
    if (widget.header case final header?)
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
        sliver: SliverToBoxAdapter(child: header),
      ),
    SliverToBoxAdapter(
      child: WordStateFilter(
        counts: WordStateCounts.of(store, widget.words),
        selected: _filter,
        onSelected: (state) => setState(() => _filter = state),
      ),
    ),
    SliverToBoxAdapter(child: _toolbar(shown)),
    if (shown.isEmpty)
      const SliverToBoxAdapter(child: _NothingHere())
    else
      for (final group in WordGroups.of(store, shown, _order))
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          sliver: _panelOf(group),
        ),
    SliverToBoxAdapter(
      child: SizedBox(height: widget.addButton == null ? 24 : 96),
    ),
  ];

  Widget _toolbar(List<Word> shown) {
    final browse = widget.onBrowse;
    final idle = _picked == null && shown.isNotEmpty;

    return WordListToolbar(
      sort: _order,
      sorts: _sorts,
      onSort: (sort) => setState(() => _sort = sort),
      onBrowse: idle && browse != null ? () => browse(_filter) : null,
      onPick: idle ? () => setState(() => _picked = {}) : null,
    );
  }

  Widget _panelOf(WordGroup group) => SliverPanelList(
    caption: group.title,
    itemCount: group.words.length,
    itemBuilder: (context, index) => _row(group.words[index]),
  );

  Widget _row(Word word) {
    final picked = _picked;

    return WordListTile(
      word: word,
      picked: picked?.contains(word.id),
      onTap: () =>
          picked == null ? openWordDetails(context, word.id) : _toggle(word.id),
      onLongPress: () => _toggle(word.id),
    );
  }

  /// The words of the filter, in the order of the dictionary or of the
  /// alphabet.
  List<Word> _shown(AppStore store) {
    final filter = _filter;
    final ordered = _order == WordSort.alphabet
        ? _alphabetical(
            cyrillic: store.settings.script == ScriptMode.cyrillicOnly,
          )
        : widget.words;

    return filter == null
        ? ordered
        : [
            for (final word in ordered)
              if (store.stateOf(word.id) == filter) word,
          ];
  }

  /// Sorts again only when the list or the script changes, not on every
  /// tap while words are being picked.
  List<Word> _alphabetical({required bool cyrillic}) {
    final words = widget.words;
    final last = _alphabet;
    if (last != null &&
        identical(last.from, words) &&
        last.cyrillic == cyrillic) {
      return last.ordered;
    }
    final ordered = WordGroups.alphabetical(words, cyrillic: cyrillic);
    _alphabet = (from: words, cyrillic: cyrillic, ordered: ordered);

    return ordered;
  }

  /// Picks a word or takes the pick back; the first pick starts picking.
  void _toggle(String wordId) => setState(() {
    final picked = _picked ?? const {};
    _picked = picked.contains(wordId)
        ? ({...picked}..remove(wordId))
        : {...picked, wordId};
  });

  void _stopPicking() => setState(() => _picked = null);
}

class _NothingHere extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Center(child: MutedText('Таких слов сейчас нет', fontSize: 15)),
    );
  }
}

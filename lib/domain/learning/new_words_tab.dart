import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/card_queue.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// State of the «Новые слова» tab of a session: words are selected into a
/// portion, then the portion is learned, then the next portion is selected.
///
/// Used by `SessionEngine`; every transition returns a new tab.
///
/// - Words already learning before the session (for example after «начать
///   учить» in the word list) fill a portion first, without selection; so
///   do the form cards of a word (ADR 0004), one entry per word. A portion
///   with form cards is learned at once: forms do not count toward the
///   daily goal, so they never wait for new words to be selected.
/// - A portion is complete at [SessionConfig.portionSize] words, or earlier
///   when new words run out. It grows past the size only to take the other
///   verb of an aspect pair: candidates keep aspect pairs side by side.
/// - Cards of a portion are learned in rounds: the first direction of every
///   word, then the second one, which keeps the two cards of one word apart.
@immutable
class NewWordsTab {
  const new({
    this.selection = const [],
    this.pending = const [],
    this.portion = const [],
    this.learning,
  });

  /// The tab at the start of a session: [candidates] in their order, with
  /// the verbs of an aspect pair side by side, and [pending] words that are
  /// learning already.
  factory start({
    required Iterable<Word> candidates,
    required SessionConfig config,
    Iterable<PortionWord> pending = const [],
  }) {
    final pendingIds = {for (final item in pending) item.word.id};
    final fresh = candidates.where((word) => !pendingIds.contains(word.id));

    return NewWordsTab(
      selection: _pairsSideBySide(fresh.toList()),
      pending: pending.toList(),
    )._settled(config);
  }

  /// New words still to be shown on selection, in order.
  final List<Word> selection;

  /// Words learning since before the session, waiting for a portion.
  final List<PortionWord> pending;

  /// Words of the current portion with the cards they are learned in.
  final List<PortionWord> portion;

  /// Cards of the portion being learned; `null` while it is selected.
  final CardQueue? learning;

  NewWordsStage get stage {
    if (learning != null) return NewWordsStage.learning;

    return selection.isEmpty ? NewWordsStage.empty : NewWordsStage.selection;
  }

  /// The word shown on selection; `null` outside selection.
  Word? get selectionWord => learning == null ? selection.firstOrNull : null;

  /// The card shown in learning; `null` outside learning.
  CardKey? get learningCard => learning?.next;

  /// Words still to deal with: on selection, in the portion and waiting.
  int get wordsLeft =>
      selection.length +
      pending.length +
      (learning?.wordIds.length ?? portion.length);

  /// The [selectionWord] was answered: «начать учить» puts it with its
  /// [learn] cards into the portion; «уже знаю» passes no cards.
  NewWordsTab afterSelection(
    SessionConfig config, {
    List<CardKey> learn = const [],
  }) {
    final word = selection.first;

    return NewWordsTab(
      selection: selection.sublist(1),
      pending: pending,
      portion: learn.isEmpty
          ? portion
          : [...portion, (word: word, cards: learn)],
    )._settled(config);
  }

  /// «Показать позже»: the [selectionWord] stays new and moves to the end.
  NewWordsTab postponed() {
    return NewWordsTab(
      selection: [...selection.skip(1), selection.first],
      pending: pending,
      portion: portion,
    );
  }

  /// «Запомнил»: [card] leaves the learning queue.
  NewWordsTab afterMemorized(CardKey card, SessionConfig config) =>
      _withQueue(learning!.remove(card))._settled(config);

  /// «Показать ещё»: [card] comes back after
  /// [SessionConfig.showAgainAfter] other cards.
  NewWordsTab afterShowAgain(CardKey card, SessionConfig config) =>
      _withQueue(learning!.sendBack(card, afterOthers: config.showAgainAfter));

  NewWordsTab _withQueue(CardQueue queue) => NewWordsTab(
    selection: selection,
    pending: pending,
    portion: portion,
    learning: queue,
  );

  /// Closes a learned portion and starts the next one when it is complete.
  NewWordsTab _settled(SessionConfig config) {
    final queue = learning;
    if (queue == null) return _filled(config);
    if (queue.isNotEmpty) return this;

    return NewWordsTab(selection: selection, pending: pending)._filled(config);
  }

  /// Fills the portion from [pending] and starts learning it when complete.
  NewWordsTab _filled(SessionConfig config) {
    final room = max(0, config.portionSize - portion.length);
    final taken = pending.take(room).toList();
    final tab = NewWordsTab(
      selection: selection,
      pending: pending.skip(taken.length).toList(),
      portion: [...portion, ...taken],
    );

    return tab._isComplete(config.portionSize) ? tab._learned(config) : tab;
  }

  bool _isComplete(int portionSize) {
    if (portion.isEmpty) return false;
    if (selection.isEmpty || _hasForms) return true;

    return portion.length >= portionSize && !_pairsWithPortion(selection.first);
  }

  bool get _hasForms =>
      portion.any((item) => item.cards.any((card) => card.isForm));

  bool _pairsWithPortion(Word word) => portion.any(
    (item) =>
        item.word.aspectPairId == word.id || word.aspectPairId == item.word.id,
  );

  NewWordsTab _learned(SessionConfig config) {
    final cards = _inRounds([
      for (final item in portion) _byDirection(item.cards),
    ]);
    if (cards.isEmpty) {
      return NewWordsTab(selection: selection, pending: pending);
    }

    return _withQueue(
      CardQueue.of(cards, minGap: config.minCardsBetweenDirections),
    );
  }

  /// The first card of every word, then the second of every word.
  static List<CardKey> _inRounds(List<List<CardKey>> perWord) {
    final rounds = perWord.fold(0, (most, cards) => max(most, cards.length));

    return [
      for (var round = 0; round < rounds; round++)
        for (final wordCards in perWord)
          if (round < wordCards.length) wordCards[round],
    ];
  }

  /// Word cards by direction; form cards keep their table order.
  static List<CardKey> _byDirection(List<CardKey> cards) =>
      cards.any((card) => card.isForm)
      ? cards
      : ([...cards]..sort(
          (first, second) =>
              first.direction.index.compareTo(second.direction.index),
        ));

  static List<Word> _pairsSideBySide(List<Word> words) {
    final byId = {for (final word in words) word.id: word};
    final placed = <String>{};
    final ordered = <Word>[];
    for (final word in words) {
      for (final next in [word, ?byId[word.aspectPairId]]) {
        if (placed.add(next.id)) ordered.add(next);
      }
    }

    return ordered;
  }
}

/// A word of a portion with the cards it is learned in.
typedef PortionWord = ({Word word, List<CardKey> cards});

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// Cards waiting in one tab of a session, in the order they are shown.
///
/// Two rules can hold a card back:
///
/// - a card sent back with [sendBack] and `afterOthers` waits until that
///   many other cards were answered;
/// - two cards of one word keep [minGap] other cards between them. Form
///   cards have no such siblings: the forms of a word may follow one
///   another.
///
/// The card shown is the first one free of both rules; when none is free,
/// the one that gets free soonest, so the queue never gets stuck. Every
/// [remove] and [sendBack] counts as one answered card.
@immutable
class CardQueue {
  /// A queue of [cards] in the given order.
  new of(Iterable<CardKey> cards, {int minGap = 5})
    : this._(
        List.unmodifiable([for (final card in cards) (card: card, readyAt: 0)]),
        answered: 0,
        lastShown: const {},
        minGap: minGap,
      );

  const new _(
    this._entries, {
    required this.answered,
    required this._lastShown,
    required this.minGap,
  });

  final List<_Entry> _entries;

  /// Last card answered for each word id, with its answer number; a form
  /// card under its own key.
  final Map<Object, _Shown> _lastShown;

  /// Cards answered from this queue so far.
  final int answered;

  /// Other cards kept between the two cards of one word.
  final int minGap;

  /// Cards in queue order.
  List<CardKey> get cards => [for (final entry in _entries) entry.card];

  int get length => _entries.length;

  bool get isEmpty => _entries.isEmpty;

  bool get isNotEmpty => _entries.isNotEmpty;

  /// Ids of the words that still have a card in the queue.
  Set<String> get wordIds => {for (final entry in _entries) entry.card.wordId};

  /// The card to show now, or `null` when the queue is empty.
  CardKey? get next {
    if (_entries.isEmpty) return null;
    final free = _entries.where((entry) => _freeAt(entry) <= answered);
    if (free.isNotEmpty) return free.first.card;

    return _entries.reduce((soonest, entry) {
      return _freeAt(entry) < _freeAt(soonest) ? entry : soonest;
    }).card;
  }

  bool contains(CardKey card) => _entries.any((entry) => entry.card == card);

  /// [card] was answered and leaves the queue.
  CardQueue remove(CardKey card) => _answered(card, _without(card));

  /// [card] was answered and comes back: after [afterOthers] other cards, or
  /// at the end when [afterOthers] is `null` or fewer cards are left.
  CardQueue sendBack(CardKey card, {int? afterOthers}) {
    final rest = _without(card);
    final index = afterOthers == null
        ? rest.length
        : min(afterOthers, rest.length);
    final readyAt = afterOthers == null ? 0 : answered + 1 + afterOthers;

    return _answered(card, [
      ...rest.take(index),
      (card: card, readyAt: readyAt),
      ...rest.skip(index),
    ]);
  }

  CardQueue _answered(CardKey card, List<_Entry> entries) {
    return CardQueue._(
      List.unmodifiable(entries),
      answered: answered + 1,
      lastShown: Map.unmodifiable({
        ..._lastShown,
        _siblingsOf(card): (card: card, number: answered),
      }),
      minGap: minGap,
    );
  }

  List<_Entry> _without(CardKey card) =>
      _entries.where((entry) => entry.card != card).toList();

  /// Answer number from which [entry] may be shown.
  int _freeAt(_Entry entry) {
    final last = _lastShown[_siblingsOf(entry.card)];
    final afterSibling = last == null || last.card == entry.card
        ? 0
        : last.number + minGap + 1;

    return max(entry.readyAt, afterSibling);
  }
}

/// What the cards kept apart share: the word of a word card.
Object _siblingsOf(CardKey card) => card.isForm ? card : card.wordId;

typedef _Entry = ({CardKey card, int readyAt});

typedef _Shown = ({CardKey card, int number});

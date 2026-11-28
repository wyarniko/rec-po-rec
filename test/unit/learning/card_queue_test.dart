import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/card_queue.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

import 'learning_fixtures.dart';

void main() {
  final words = artificialWords(8);
  final cards = [for (final word in words) production(word)];

  /// Answers the queue to the end; [again] decides which answers send the
  /// card back after three others. Returns the cards in the order shown.
  List<CardKey> drain(
    CardQueue start, {
    bool Function(int answer, CardKey card)? again,
  }) {
    final shown = <CardKey>[];
    var queue = start;
    while (queue.next != null) {
      final card = queue.next!;
      final back = again?.call(shown.length, card) ?? false;
      shown.add(card);
      queue = back ? queue.sendBack(card, afterOthers: 3) : queue.remove(card);
    }

    return shown;
  }

  test('shows cards in the given order', () {
    expect(drain(CardQueue.of(cards.take(4))), cards.take(4));
  });

  test('a card sent back returns after three others', () {
    final shown = drain(
      CardQueue.of(cards.take(5)),
      again: (answer, card) => answer == 0,
    );

    expect(shown, [cards[0], cards[1], cards[2], cards[3], cards[0], cards[4]]);
  });

  test('with fewer than three others left it goes to the end', () {
    final shown = drain(
      CardQueue.of(cards.take(3)),
      again: (answer, card) => answer == 0,
    );

    expect(shown, [cards[0], cards[1], cards[2], cards[0]]);
  });

  test('a single card sent back comes right back', () {
    final queue = CardQueue.of([cards[0]]).sendBack(cards[0], afterOthers: 3);

    expect(queue.next, cards[0]);
  });

  test('sent back without a count it goes to the end', () {
    final queue = CardQueue.of(cards.take(5)).sendBack(cards[0]);

    expect(queue.cards, [...cards.skip(1).take(4), cards[0]]);
  });

  test('two cards of one word keep the gap when possible', () {
    final pairs = [
      for (final word in words.take(6)) recognition(word),
      for (final word in words.take(6)) production(word),
    ];

    final shown = drain(CardQueue.of(pairs));

    expect(shown, pairs);
    for (final word in words.take(6)) {
      final first = shown.indexOf(recognition(word));
      final second = shown.indexOf(production(word));
      expect(second - first - 1, greaterThanOrEqualTo(5));
    }
  });

  test('a sibling too close waits for other cards', () {
    // The second card of the first word is next in line but only one card
    // was shown since its sibling: the others go first.
    final order = [
      recognition(words[0]),
      production(words[0]),
      ...cards.skip(1).take(6),
    ];

    final shown = drain(CardQueue.of(order));

    expect(shown.indexOf(production(words[0])), 6);
  });

  test('never gets stuck when the gap is impossible', () {
    final order = [recognition(words[0]), production(words[0])];

    expect(drain(CardQueue.of(order)), order);
  });

  test('counts answers and words', () {
    final queue = CardQueue.of([
      recognition(words[0]),
      production(words[0]),
      production(words[1]),
    ]).remove(recognition(words[0]));

    expect(queue.answered, 1);
    expect(queue.length, 2);
    expect(queue.wordIds, {words[0].id, words[1].id});
    expect(queue.contains(production(words[1])), true);
    expect(queue.contains(recognition(words[0])), false);
  });
}

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/form_choice_options.dart';
import 'package:rec_po_rec/domain/learning/form_deck.dart';
import 'package:rec_po_rec/domain/learning/form_explanation.dart';
import 'package:rec_po_rec/domain/learning/forms_unlocked.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  group('FormCard.allOf', () {
    test('makes one card per form in table order', () {
      final cards = bitiForms();

      expect([for (final card in cards) card.form], ['sam', 'smo', 'si', 'je']);
      expect(cards.first.key, const CardKey.form('biti', 'sam'));
    });

    test('gathers the sentences of a form', () {
      final cards = FormCard.allOf(biti, [
        bitiSentence('sam', [(0, 0)], serbian: 'Gladan sam.'),
        bitiSentence('sam', [(0, 0)], serbian: 'Abc sam.'),
      ]);

      expect(cards.single.sentences.map((one) => one.serbian), [
        'Gladan sam.',
        'Abc sam.',
      ]);
    });

    test('leaves out sentences whose cell no longer holds the form', () {
      final cards = FormCard.allOf(biti, [
        bitiSentence('sam', [(1, 0)]),
        bitiSentence('si', [(5, 0)]),
        bitiSentence('je', [(2, 0)]),
      ]);

      expect([for (final card in cards) card.form], ['je']);
    });

    test('takes the next sentence on every answer', () {
      final card = FormCard.allOf(biti, [
        bitiSentence('sam', [(0, 0)], serbian: 'A sam.'),
        bitiSentence('sam', [(0, 0)], serbian: 'B sam.'),
      ]).single;

      expect(
        [for (var n = 0; n < 3; n++) card.sentenceFor(n).serbian],
        ['A sam.', 'B sam.', 'A sam.'],
      );
    });

    test('reads every spelling of a cell', () {
      expect(
        FormCard.spellingsIn(biti, bitiSentence('sam', [(0, 0)]).cells.first),
        ['jesam', 'sam'],
      );
    });
  });

  group('FormSentence.gap', () {
    test('finds the form as a whole word, whatever its case', () {
      final sentence = bitiSentence('sam', [(0, 0)], serbian: 'Sam, sami.');

      expect(sentence.gap, (before: '', form: 'Sam', after: ', sami.'));
    });

    test('is null when the form is not a word of the sentence', () {
      expect(bitiSentence('sam', [(0, 0)], serbian: 'Sami.').gap, isNull);
    });
  });

  group('formChoiceOptions', () {
    test('offers other forms of the word, never another right one', () {
      final card = bitiForms().first;
      final explanation = FormExplanation.of(card, card.sentences.first);

      for (var seed = 0; seed < 20; seed++) {
        final options = formChoiceOptions(
          card: card,
          explanation: explanation,
          random: Random(seed),
        );

        expect(options, hasLength(4));
        expect(options, contains('sam'));
        expect(options, isNot(contains('jesam')));
        expect(options.toSet(), hasLength(4));
      }
    });

    test('offers fewer when the word has few forms', () {
      final card = FormCard.allOf(biti, [
        bitiSentence('je', [(2, 0)]),
      ]).single;
      final explanation = FormExplanation.of(card, card.sentences.first);

      final options = formChoiceOptions(
        card: card,
        explanation: explanation,
        random: Random(1),
        count: 10,
      );

      expect(options.toSet(), {
        'je',
        'jesam',
        'sam',
        'smo',
        'si',
        'abc',
        'abd',
      });
    });
  });

  group('FormExplanation', () {
    test('names the cell and the other spellings in it', () {
      final card = bitiForms().first;

      final explanation = FormExplanation.of(card, card.sentences.first);

      expect(explanation.cellsText, 'настоящее время, 1-е лицо, ед. ч.');
      expect(explanation.variants, ['jesam']);
      expect(explanation.answers, ['sam', 'jesam']);
    });

    test('names every cell the sentence may fill', () {
      final card = FormCard.allOf(biti, [
        bitiSentence('je', [(2, 0), (2, 0)]),
      ]).single;

      final explanation = FormExplanation.of(card, card.sentences.first);

      expect(explanation.cells, hasLength(2));
      expect(explanation.cellsText, contains('; '));
    });
  });

  group('formsUnlocked', () {
    bool unlocked(
      Map<CardKey, CardProgress> progress, {
      List<Direction> directions = const [Direction.production],
    }) => formsUnlocked(
      'biti',
      directions: directions,
      progress: progress,
      threshold: const Duration(days: 5),
    );

    test('opens at an interval of five days', () {
      final held = heldCard('biti', Direction.production);
      final short = heldCard(
        'biti',
        Direction.production,
        interval: const Duration(days: 1),
      );

      expect(unlocked({held.key: held}), isTrue);
      expect(unlocked({short.key: short}), isFalse);
    });

    test('needs every enabled direction', () {
      final held = heldCard('biti', Direction.production);
      final directions = [Direction.recognition, Direction.production];

      expect(unlocked({held.key: held}, directions: directions), isFalse);
    });

    test('a mastered card holds', () {
      const mastered = CardProgress(
        key: CardKey('biti', Direction.production),
        state: LearningState.mastered,
      );

      expect(unlocked({mastered.key: mastered}), isTrue);
    });

    test('a reset, familiar or learning word gives no forms', () {
      for (final state in [LearningState.familiar, LearningState.learning]) {
        final card = CardProgress(
          key: const CardKey('biti', Direction.production),
          state: state,
          interval: const Duration(days: 9),
        );

        expect(unlocked({card.key: card}), isFalse, reason: state.name);
      }
      expect(unlocked(const {}), isFalse);
    });
  });

  group('FormDeck', () {
    CardProgress learning(FormCard card) =>
        CardProgress(key: card.key, state: LearningState.learning);

    test('learns cards learning first, then new ones up to the limit', () {
      final [sam, smo, si, je] = bitiForms();

      final deck = FormDeck.build(
        cards: [sam, smo, si, je],
        progress: {si.key: learning(si)},
        newLeft: 2,
        now: t0,
      );

      expect(deck.toLearn, [si, sam, smo]);
      expect(deck.progress.keys, [si.key]);
      expect(deck.cards.keys, hasLength(4));
    });

    test('no new cards once today’s limit is used', () {
      final deck = FormDeck.build(
        cards: bitiForms(),
        progress: const {},
        newLeft: -1,
        now: t0,
      );

      expect(deck.toLearn, isEmpty);
      expect(deck.isEmpty, isTrue);
    });

    test('reviews cards whose time came, the longest waiting first', () {
      final [sam, smo, si, _] = bitiForms();
      final late = reviewingCard(sam.key, dueAt: t0);
      final early = reviewingCard(smo.key, dueAt: t0.subtract(_hour));
      final later = reviewingCard(si.key, dueAt: t0.add(_hour));

      final deck = FormDeck.build(
        cards: [sam, smo, si],
        progress: {
          for (final card in [late, early, later]) card.key: card,
        },
        newLeft: 0,
        now: t0,
      );

      expect(deck.due, [early, late]);
      expect(deck.toLearn, isEmpty);
    });

    test('counts form cards started today', () {
      AnswerLogEntry entry(CardKey card, DateTime at, LearningState before) =>
          AnswerLogEntry(
            at: at,
            card: card,
            phase: LearningPhase.learning,
            knew: false,
            stateBefore: before,
            stateAfter: LearningState.learning,
          );
      const sam = CardKey.form('biti', 'sam');
      const si = CardKey.form('biti', 'si');
      final log = [
        entry(sam, t0, LearningState.newWord),
        entry(sam, t0.add(_hour), LearningState.learning),
        entry(si, t0.subtract(const Duration(days: 1)), LearningState.newWord),
        entry(
          const CardKey('voda', Direction.production),
          t0,
          LearningState.newWord,
        ),
      ];

      expect(FormDeck.newToday(log, t0.add(_hour)), 1);
    });
  });
}

const _hour = Duration(hours: 1);

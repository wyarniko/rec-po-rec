import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/form_deck.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  /// A deck of [toLearn] and [due] form cards of [biti].
  FormDeck deck({
    List<FormCard> toLearn = const [],
    List<CardProgress> due = const [],
  }) => FormDeck(
    toLearn: toLearn,
    due: due,
    cards: {for (final card in bitiForms()) card.key: card},
    progress: {for (final card in due) card.key: card},
  );

  group('learning', () {
    test('a new form card skips selection', () {
      final [sam, smo, ...] = bitiForms();
      final engine = session(forms: deck(toLearn: [sam, smo]));

      final card = engine.current!;
      expect(card.phase, LearningPhase.learning);
      expect(card.form, sam);
      expect(card.key, sam.key);
      expect(card.word, biti);
    });

    test('«показать ещё» starts learning and brings the card back', () {
      final [sam, smo, ...] = bitiForms();
      final engine = session(forms: deck(toLearn: [sam, smo]));

      final result = engine.answer(knew: false, now: t0);

      expect(result.progress.single.key, sam.key);
      expect(result.progress.single.state, LearningState.learning);
      expect(result.log.single.stateBefore, LearningState.newWord);
      expect(engine.current?.form, smo);
      engine.answer(knew: true, now: t0);
      expect(engine.current?.form, sam);
    });

    test('«запомнил» sends a new form card to review, outside the goal', () {
      final engine = session(forms: deck(toLearn: [bitiForms().first]));

      final result = engine.answer(knew: true, now: t0);

      final card = result.progress.single;
      expect(card.state, LearningState.reviewing);
      expect(card.dueAt, t0.add(const Duration(minutes: 30)));
      expect(result.log.single.stateBefore, LearningState.newWord);
      expect(result.log.single.memorized, isFalse);
      expect(engine.current, isNull);
    });

    test('a form card learning since earlier keeps its progress', () {
      final sam = bitiForms().first;
      final started = CardProgress(
        key: sam.key,
        state: LearningState.learning,
        lastAnsweredAt: t0,
      );
      final engine = session(
        forms: FormDeck(
          toLearn: [sam],
          cards: {sam.key: sam},
          progress: {sam.key: started},
        ),
      );

      final result = engine.answer(knew: false, now: t0);

      expect(result.progress, isEmpty);
      expect(result.log.single.stateBefore, LearningState.learning);
    });

    test('forms are learned before new words are selected', () {
      final [sam, smo, ...] = bitiForms();
      final engine = session(
        candidates: [voda],
        forms: deck(toLearn: [sam, smo]),
      );

      final shown = answerAll(engine, knew: true, limit: 2);

      expect([for (final card in shown) card.form], [sam, smo]);
      expect(engine.current?.word, voda);
      expect(engine.current?.phase, LearningPhase.selection);
    });

    test('words learning since earlier share the portion of forms', () {
      final sam = bitiForms().first;
      final learning = CardProgress(
        key: production(voda),
        state: LearningState.learning,
      );
      final engine = session(
        candidates: [ruka],
        words: [voda],
        progress: {learning.key: learning},
        forms: deck(toLearn: [sam]),
      );

      final shown = answerAll(engine, knew: true, limit: 2);

      expect([for (final card in shown) card.key], [learning.key, sam.key]);
      expect(engine.current?.word, ruka);
    });

    test('a word card learning is not mistaken for a form', () {
      const formLearning = CardProgress(
        key: CardKey.form('biti', 'sam'),
        state: LearningState.learning,
      );
      final engine = session(
        words: [biti],
        progress: {formLearning.key: formLearning},
      );

      expect(engine.current, isNull);
      expect(engine.hasNoNewWords, isTrue);
    });

    test('a review session learns no forms', () {
      final engine = session(
        mode: SessionMode.review,
        forms: deck(toLearn: bitiForms()),
      );

      expect(engine.countOf(SessionTab.newWords), 0);
    });

    test('undo of the first answer makes the form new again', () {
      final sam = bitiForms().first;
      final engine = session(forms: deck(toLearn: [sam]))
        ..answer(knew: true, now: t0);

      final undo = engine.undo()!;

      expect(undo.remove, [sam.key]);
      expect(engine.current?.form, sam);
      expect(engine.progress.containsKey(sam.key), isFalse);
    });
  });

  group('review', () {
    test('due form cards come among the words by due time', () {
      final [sam, smo, ...] = bitiForms();
      final word = reviewingCard(production(voda), dueAt: t0);
      final early = reviewingCard(sam.key, dueAt: t0.subtract(_hour));
      final late = reviewingCard(smo.key, dueAt: t0.add(_hour));
      final engine = session(
        mode: SessionMode.review,
        words: [voda],
        due: [word],
        forms: deck(due: [early, late]),
        config: const SessionConfig(minCardsBetweenDirections: 0),
      );

      final shown = answerAll(engine, knew: true);

      expect(
        [for (final card in shown) card.key],
        [sam.key, word.key, smo.key],
      );
      expect(shown.first.phase, LearningPhase.review);
      expect(shown.first.reviewNumber, 1);
    });

    test('recalled forms count in the review progress', () {
      final sam = bitiForms().first;
      final engine = session(
        mode: SessionMode.review,
        words: [voda],
        due: [reviewingCard(production(voda), dueAt: t0)],
        forms: deck(due: [reviewingCard(sam.key, dueAt: t0)]),
      );

      answerAll(engine, knew: true);

      expect(engine.recalledCount, 2);
    });

    test('a new-words session reviews no forms', () {
      final sam = bitiForms().first;
      final engine = session(
        forms: deck(due: [reviewingCard(sam.key, dueAt: t0)]),
      );

      expect(engine.countOf(SessionTab.review), 0);
    });
  });
}

const _hour = Duration(hours: 1);

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  group('side shown', () {
    test('Serbian by default', () {
      expect(
        session(candidates: [voda]).current?.direction,
        Direction.recognition,
      );
    });

    test('Russian when chosen', () {
      const settings = AppSettings(
        selectionLanguage: SelectionLanguage.russian,
      );

      expect(
        session(candidates: [voda], settings: settings).current?.direction,
        Direction.production,
      );
    });

    test('«случайно» draws each word from the given random', () {
      const settings = AppSettings(selectionLanguage: SelectionLanguage.random);
      List<Direction> sides(int seed) {
        final engine = session(
          candidates: artificialWords(12),
          settings: settings,
          random: Random(seed),
        );

        return [
          for (final card in answerAll(engine, knew: true)) card.direction,
        ];
      }

      expect(sides(1), sides(1));
      expect(sides(1).toSet(), Direction.values.toSet());
    });
  });

  test('new words come in the given order (by frequency)', () {
    final engine = session(candidates: [stolica, voda, ruka]);

    expect(wordIds(answerAll(engine, knew: true)), ['stolica', 'voda', 'ruka']);
  });

  group('«уже знаю»', () {
    test('makes the word familiar and shows the next one', () {
      final engine = session(candidates: [voda, ruka]);

      final result = engine.answer(knew: true, now: t0);

      expect(result.progress, hasLength(1));
      expect(result.progress.single.key, production(voda));
      expect(result.progress.single.state, LearningState.familiar);
      final entry = result.log.single;
      expect(entry.phase, LearningPhase.selection);
      expect(entry.knew, true);
      expect(entry.at, t0);
      expect(entry.stateBefore, LearningState.newWord);
      expect(entry.stateAfter, LearningState.familiar);
      expect(engine.current?.word, ruka);
      expect(engine.countOf(SessionTab.newWords), 1);
      expect(engine.progress[production(voda)]?.state, LearningState.familiar);
    });

    test('covers every enabled direction', () {
      const settings = AppSettings(reviewDirection: DirectionMode.both);
      final engine = session(candidates: [voda], settings: settings);

      final result = engine.answer(knew: true, now: t0);

      expect(result.progress.map((card) => card.key), [
        recognition(voda),
        production(voda),
      ]);
    });

    test('does not fill the portion', () {
      final engine = session(candidates: artificialWords(7));

      answerTimes(engine, 2, knew: true);
      answerTimes(engine, 4, knew: false);

      expect(engine.newWordsStage, NewWordsStage.selection);
      expect(engine.portionWordCount, 4);
      engine.answer(knew: false, now: t0);
      expect(engine.newWordsStage, NewWordsStage.learning);
    });
  });

  group('«начать учить»', () {
    test('starts the cards of the learning direction', () {
      final engine = session(candidates: [voda, ruka]);

      final result = engine.answer(knew: false, now: t0);

      expect(result.progress.single.key, production(voda));
      expect(result.progress.single.state, LearningState.learning);
      expect(result.log.single.stateAfter, LearningState.learning);
      expect(engine.portionWordCount, 1);
      expect(engine.current?.word, ruka);
    });

    test('with both directions starts two cards', () {
      const settings = AppSettings(learningDirection: DirectionMode.both);
      final engine = session(candidates: [voda, ruka], settings: settings);

      final result = engine.answer(knew: false, now: t0);

      expect(result.progress.map((card) => card.key), [
        recognition(voda),
        production(voda),
      ]);
      expect(result.log, hasLength(2));
    });

    test('with one random direction starts the word’s stable one', () {
      const settings = AppSettings(learningDirection: DirectionMode.randomOne);
      final engine = session(candidates: [voda, ruka], settings: settings);

      final started = [
        for (var i = 0; i < 2; i++)
          engine.answer(knew: false, now: t0).progress.single.key,
      ];

      expect(started, [
        CardKey(
          voda.id,
          activeDirections(DirectionMode.randomOne, voda.id).single,
        ),
        CardKey(
          ruka.id,
          activeDirections(DirectionMode.randomOne, ruka.id).single,
        ),
      ]);
      expect(wordIds(answerAll(engine, knew: true)), ['voda', 'ruka']);
    });

    test('a portion of five words goes to learning', () {
      final words = artificialWords(7);
      final engine = session(candidates: words);

      answerTimes(engine, 4, knew: false);
      expect(engine.newWordsStage, NewWordsStage.selection);
      engine.answer(knew: false, now: t0);

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(engine.learningCardsLeft, 5);
      expect(engine.current?.phase, LearningPhase.learning);
      expect(engine.current?.word, words.first);
      // Words left in the tab: five in the portion, two on selection.
      expect(engine.newWordsLeft, 7);
    });

    test('a smaller portion when new words run out', () {
      final engine = session(candidates: [voda, ruka]);

      answerTimes(engine, 2, knew: false);

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(engine.learningCardsLeft, 2);
    });
  });

  group('aspect pair', () {
    final words = [...artificialWords(4), pisati, artificialWord(5), napisati];

    test('the pair verb is shown right after its partner', () {
      final engine = session(candidates: words);

      final shown = wordIds(answerAll(engine, knew: true));

      expect(shown, ['w1', 'w2', 'w3', 'w4', 'pisati', 'napisati', 'w5']);
    });

    test('both verbs go into one portion', () {
      final engine = session(candidates: words);

      answerTimes(engine, 5, knew: false);
      expect(engine.newWordsStage, NewWordsStage.selection);
      expect(engine.current?.word, napisati);
      engine.answer(knew: false, now: t0);

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(engine.portionWordCount, 6);
    });

    test('a known pair verb leaves the portion at five', () {
      final engine = session(candidates: words);

      answerTimes(engine, 5, knew: false);
      engine.answer(knew: true, now: t0);

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(engine.portionWordCount, 5);
    });
  });

  group('false friend', () {
    test('needs the translation revealed before «уже знаю»', () {
      final engine = session(candidates: [ponos, voda]);

      expect(engine.current?.requiresRevealBeforeKnown, true);
      engine.answer(knew: true, now: t0);
      expect(engine.current?.requiresRevealBeforeKnown, false);
    });

    test('only on selection', () {
      final engine = session(candidates: [ponos]);
      engine.answer(knew: false, now: t0);

      expect(engine.current?.phase, LearningPhase.learning);
      expect(engine.current?.requiresRevealBeforeKnown, false);
    });
  });

  group('«показать позже»', () {
    test('keeps the word new and moves it to the end', () {
      final engine = session(candidates: [voda, ruka, ponos]);

      engine.showLater();

      expect(engine.current?.word, ruka);
      expect(engine.progress, isEmpty);
      expect(wordIds(answerAll(engine, knew: true)), ['ruka', 'ponos', 'voda']);
    });

    test('only on selection', () {
      final engine = session(candidates: [voda]);
      engine.answer(knew: false, now: t0);

      expect(engine.showLater, throwsStateError);
    });
  });
}

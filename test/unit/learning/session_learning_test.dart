import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_engine.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  /// A session whose first portion of [words] is already selected.
  SessionEngine learning(
    List<Word> words, {
    AppSettings settings = const AppSettings(),
    SessionConfig config = const SessionConfig(),
  }) {
    final engine = session(
      candidates: words,
      settings: settings,
      config: config,
    );
    answerTimes(engine, words.length, knew: false);

    return engine;
  }

  /// Smallest number of other cards shown between the two cards of a word.
  int smallestGap(List<SessionCard> shown) {
    var smallest = shown.length;
    for (var i = 0; i < shown.length; i++) {
      for (var j = i + 1; j < shown.length; j++) {
        final sameWord = shown[i].word == shown[j].word;
        if (sameWord && shown[i].direction != shown[j].direction) {
          smallest = j - i - 1 < smallest ? j - i - 1 : smallest;
        }
      }
    }

    return smallest;
  }

  test('shows the translation side by default', () {
    final engine = learning([voda]);

    expect(engine.current?.phase, LearningPhase.learning);
    expect(engine.current?.direction, Direction.production);
  });

  test('«запомнил» puts the card on review in 30 minutes', () {
    final engine = learning([voda]);
    final now = t0.add(const Duration(minutes: 2));

    final result = engine.answer(knew: true, now: now);

    final card = result.progress.single;
    expect(card.state, LearningState.reviewing);
    expect(card.reviewNumber, 1);
    expect(card.dueAt, now.add(const Duration(minutes: 30)));
    final entry = result.log.single;
    expect(entry.memorized, true);
    expect(entry.phase, LearningPhase.learning);
    expect(entry.intervalBefore, isNull);
    expect(entry.intervalAfter, const Duration(minutes: 30));
    expect(engine.hasNoNewWords, true);
  });

  test('«показать ещё» brings the card back after three others', () {
    final words = artificialWords(5);
    final engine = learning(words);

    final result = engine.answer(knew: false, now: t0);

    expect(result.progress, isEmpty);
    expect(result.log.single.knew, false);
    expect(result.log.single.stateAfter, LearningState.learning);
    expect(
      engine.progress[production(words.first)]?.state,
      LearningState.learning,
    );
    expect(wordIds(answerAll(engine, knew: true)), [
      'w2',
      'w3',
      'w4',
      'w1',
      'w5',
    ]);
  });

  test('«показать ещё» with fewer than three others left: to the end', () {
    final engine = learning([voda, ruka]);

    engine.answer(knew: false, now: t0);

    expect(wordIds(answerAll(engine, knew: true)), ['ruka', 'voda']);
  });

  test('the last card comes back until memorized', () {
    final engine = learning([voda]);

    answerTimes(engine, 3, knew: false);

    expect(engine.current?.word, voda);
    expect(engine.learningCardsLeft, 1);
  });

  test('a learned portion is followed by the next selection', () {
    final words = artificialWords(6);
    final engine = session(candidates: words);
    answerTimes(engine, 5, knew: false);

    answerTimes(engine, 5, knew: true);

    expect(engine.newWordsStage, NewWordsStage.selection);
    expect(engine.current?.word, words.last);
    expect(engine.portionWordCount, 0);
  });

  group('both directions', () {
    const both = AppSettings(learningDirection: DirectionMode.both);

    test('two cards of one word keep five others between them', () {
      final engine = learning(
        artificialWords(6),
        settings: both,
        config: const SessionConfig(portionSize: 6),
      );

      final shown = answerAll(engine, knew: true);

      expect(shown, hasLength(12));
      expect(smallestGap(shown), 5);
    });

    test('a portion of five keeps them as far apart as it can', () {
      final engine = learning(artificialWords(5), settings: both);

      final shown = answerAll(engine, knew: true);

      expect(shown, hasLength(10));
      expect(smallestGap(shown), 4);
    });

    test('«показать ещё» does not bring the other card too close', () {
      final engine = learning(
        artificialWords(6),
        settings: both,
        config: const SessionConfig(portionSize: 6),
      );
      // The first card is shown again once; it returns after three others,
      // and its other direction then waits for five more cards.
      engine.answer(knew: false, now: t0);
      final shown = answerAll(engine, knew: true);

      expect(
        [
          for (final card in shown)
            [
              if (card.direction == Direction.recognition) 'r' else 'p',
              card.word.id.substring(1),
            ].join(),
        ],
        [
          'r2',
          'r3',
          'r4',
          'r1',
          'r5',
          'r6',
          'p2',
          'p3',
          'p4',
          'p1',
          'p5',
          'p6',
        ],
      );
      expect(smallestGap(shown), 5);
    });
  });

  group('words learning since an earlier session', () {
    Map<CardKey, CardProgress> learningCards(Iterable<Word> words) => {
      for (final word in words)
        production(word): CardProgress(
          key: production(word),
          state: LearningState.learning,
        ),
    };

    test('fill the portion first', () {
      final candidates = artificialWords(5);
      final engine = session(
        candidates: candidates,
        words: [voda, ruka],
        progress: learningCards([voda, ruka]),
      );

      expect(engine.newWordsStage, NewWordsStage.selection);
      expect(engine.portionWordCount, 2);
      answerTimes(engine, 3, knew: false);

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(wordIds(answerAll(engine, knew: true, limit: 5)), [
        'voda',
        'ruka',
        'w1',
        'w2',
        'w3',
      ]);
    });

    test('five of them are learned without selection', () {
      final waiting = [voda, ruka, ponos, slovo, stolica, injekcija];
      final engine = session(
        candidates: artificialWords(2),
        words: waiting,
        progress: learningCards(waiting),
      );

      expect(engine.newWordsStage, NewWordsStage.learning);
      expect(engine.learningCardsLeft, 5);
      answerTimes(engine, 5, knew: true);
      // The sixth starts the next portion, filled up on selection.
      expect(engine.newWordsStage, NewWordsStage.selection);
      expect(engine.portionWordCount, 1);
    });
  });
}

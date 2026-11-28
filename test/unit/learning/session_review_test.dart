import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  final dueVoda = reviewingCard(production(voda), dueAt: t0);
  final dueRuka = reviewingCard(
    production(ruka),
    dueAt: t0,
    reviewNumber: 2,
    interval: const Duration(hours: 3),
  );
  final now = t0.add(const Duration(minutes: 10));

  test('«вспомнил» schedules the next review and leaves the session', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueVoda],
      words: [voda],
    );

    final result = engine.answer(knew: true, now: now);

    final card = result.progress.single;
    expect(card.reviewNumber, 2);
    expect(card.interval, const Duration(hours: 3));
    expect(card.dueAt, now.add(const Duration(hours: 3)));
    final entry = result.log.single;
    expect(entry.phase, LearningPhase.review);
    expect(entry.knew, true);
    expect(entry.intervalBefore, const Duration(minutes: 30));
    expect(entry.intervalAfter, const Duration(hours: 3));
    expect(entry.stateBefore, LearningState.reviewing);
    expect(entry.stateAfter, LearningState.reviewing);
    expect(engine.recalledCount, 1);
    expect(engine.hasNothingToReview, true);
    expect(engine.nextDueAt(now), card.dueAt);
  });

  test('recalled on the threshold review: mastered', () {
    final threshold = reviewingCard(
      production(voda),
      dueAt: t0,
      reviewNumber: 6,
      interval: const Duration(days: 60),
    );
    final engine = session(
      mode: SessionMode.review,
      due: [threshold],
      words: [voda],
    );

    final result = engine.answer(knew: true, now: now);

    expect(result.progress.single.state, LearningState.mastered);
    expect(result.log.single.stateAfter, LearningState.mastered);
  });

  test('the threshold comes from settings', () {
    final long = reviewingCard(
      production(voda),
      dueAt: t0,
      reviewNumber: 5,
      interval: const Duration(days: 30),
    );
    final engine = session(
      mode: SessionMode.review,
      due: [long],
      words: [voda],
      settings: const AppSettings(masteryThresholdDays: 30),
    );

    expect(
      engine.answer(knew: true, now: now).progress.single.state,
      LearningState.mastered,
    );
  });

  test('«не вспомнил» shortens the next interval and keeps the card', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueRuka, dueVoda],
      words: [voda, ruka],
    );

    final forgot = engine.answer(knew: false, now: now);

    final card = forgot.progress.single;
    expect(card.key, production(ruka));
    expect(card.reviewNumber, 2);
    expect(card.ease, 2.0);
    expect(card.interval, const Duration(hours: 3));
    expect(card.dueAt, now.add(const Duration(hours: 3)));
    expect(forgot.log.single.knew, false);
    expect(engine.reviewLeft, 2);
    expect(engine.recalledCount, 0);
    // The forgotten card went to the end of the queue.
    expect(wordIds(answerAll(engine, knew: true, at: now)), ['voda', 'ruka']);
    expect(engine.recalledCount, 2);
  });

  test('a forgotten card is shown again until recalled; '
      'only the first answer changes the schedule', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueRuka],
      words: [ruka],
    );
    final scheduled = engine.answer(knew: false, now: now).progress.single;

    expect(engine.current?.word, ruka);
    expect(engine.current?.reviewNumber, 2);
    final again = engine.answer(knew: false, now: now);
    final recalled = engine.answer(knew: true, now: now);

    expect(again.progress, isEmpty);
    expect(again.log.single.knew, false);
    expect(recalled.progress, isEmpty);
    expect(recalled.log.single.knew, true);
    expect(engine.progress[production(ruka)], scheduled);
    expect(engine.hasNothingToReview, true);
  });

  test('two directions of a word are kept apart in review too', () {
    final cards = [
      reviewingCard(recognition(voda), dueAt: t0),
      reviewingCard(production(voda), dueAt: t0),
      for (final word in artificialWords(5))
        reviewingCard(production(word), dueAt: t0),
    ];
    final engine = session(
      mode: SessionMode.review,
      due: cards,
      words: [voda, ...artificialWords(5)],
    );

    final shown = wordIds(answerAll(engine, knew: true));

    expect(shown, ['voda', 'w1', 'w2', 'w3', 'w4', 'w5', 'voda']);
  });

  test('cards answered in a session are kept in its progress', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueVoda],
      words: [voda],
      progress: {
        production(ponos): CardProgress(
          key: production(ponos),
          state: LearningState.familiar,
        ),
      },
    );
    engine.answer(knew: true, now: now);

    expect(engine.progress[production(voda)]?.reviewNumber, 2);
    expect(engine.progress[production(ponos)]?.state, LearningState.familiar);
  });
}

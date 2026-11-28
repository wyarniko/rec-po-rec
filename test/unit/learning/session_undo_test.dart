import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  final t1 = t0.add(const Duration(minutes: 1));
  final t2 = t0.add(const Duration(minutes: 2));
  final dueVoda = reviewingCard(production(voda), dueAt: t0);

  test('nothing to undo at the start', () {
    final engine = session(candidates: [voda]);

    expect(engine.canUndo, false);
    expect(engine.undo(), isNull);
  });

  test('«уже знаю» undone: the word is back and new', () {
    final engine = session(candidates: [voda, ruka]);
    engine.answer(knew: true, now: t1);

    final undo = engine.undo()!;

    expect(undo.remove, [production(voda)]);
    expect(undo.restore, isEmpty);
    expect(undo.cards, [production(voda)]);
    expect(undo.logSince, t1);
    expect(engine.current?.word, voda);
    expect(engine.current?.phase, LearningPhase.selection);
    expect(engine.progress.containsKey(production(voda)), false);
    expect(engine.canUndo, false);
  });

  test('«запомнил» undone: the card is learning again', () {
    final engine = session(candidates: [voda]);
    final started = engine.answer(knew: false, now: t1).progress.single;
    engine.answer(knew: true, now: t2);

    final undo = engine.undo()!;

    expect(undo.restore, [started]);
    expect(undo.remove, isEmpty);
    expect(undo.logSince, t2);
    expect(engine.current?.phase, LearningPhase.learning);
    expect(engine.current?.word, voda);
    expect(engine.progress[production(voda)], started);
    expect(engine.hasNoNewWords, false);
  });

  test('the swipe that completed a portion is undone back to selection', () {
    final words = artificialWords(5);
    final engine = session(candidates: words);
    answerTimes(engine, 5, knew: false);
    expect(engine.newWordsStage, NewWordsStage.learning);

    final undo = engine.undo()!;

    expect(undo.remove, [production(words.last)]);
    expect(engine.newWordsStage, NewWordsStage.selection);
    expect(engine.current?.word, words.last);
    expect(engine.portionWordCount, 4);
  });

  test('«показать ещё» undone: the same card is on screen again', () {
    final engine = session(candidates: [voda, ruka]);
    answerTimes(engine, 2, knew: false);
    final before = engine.progress[production(voda)];
    engine.answer(knew: false, now: t1);
    expect(engine.current?.word, ruka);

    final undo = engine.undo()!;

    // Unchanged, but listed so that its log entry can go with it.
    expect(undo.restore, [before]);
    expect(undo.logSince, t1);
    expect(engine.current?.word, voda);
  });

  test('a review answer undone: schedule and counter come back', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueVoda],
      words: [voda],
    );
    engine.answer(knew: true, now: t1);

    final undo = engine.undo()!;

    expect(undo.restore, [dueVoda]);
    expect(engine.progress[production(voda)], dueVoda);
    expect(engine.recalledCount, 0);
    expect(engine.current?.word, voda);
    expect(engine.hasNothingToReview, false);
  });

  test('«не вспомнил» undone and answered again counts as a first answer', () {
    final engine = session(
      mode: SessionMode.review,
      due: [dueVoda],
      words: [voda],
    );
    engine.answer(knew: false, now: t1);
    engine.undo();

    final recalled = engine.answer(knew: true, now: t1);

    expect(recalled.progress.single.reviewNumber, 2);
    expect(recalled.progress.single.ease, 2.75);
  });

  test('undo returns to the tab of the undone swipe', () {
    final engine = session(
      mode: SessionMode.mixed,
      candidates: [ruka],
      due: [dueVoda],
      words: [voda],
    );
    engine.answer(knew: true, now: t1);
    expect(engine.activeTab, SessionTab.newWords);

    engine.undo();

    expect(engine.activeTab, SessionTab.review);
    expect(engine.current?.word, voda);
  });

  test('swipes are undone one by one, last first', () {
    final engine = session(candidates: [voda, ruka, ponos]);
    engine.answer(knew: true, now: t0);
    engine.answer(knew: false, now: t1);
    engine.answer(knew: true, now: t2);

    expect(engine.undo()?.logSince, t2);
    expect(engine.current?.word, ponos);
    expect(engine.undo()?.logSince, t1);
    expect(engine.current?.word, ruka);
    expect(engine.undo()?.logSince, t0);
    expect(engine.current?.word, voda);
    expect(engine.progress, isEmpty);
    expect(engine.canUndo, false);
  });

  test('«показать позже» is undone without touching storage', () {
    final engine = session(candidates: [voda, ruka]);
    engine.showLater();

    final undo = engine.undo()!;

    expect(undo.restore, isEmpty);
    expect(undo.remove, isEmpty);
    expect(undo.logSince, isNull);
    expect(engine.current?.word, voda);
  });
}

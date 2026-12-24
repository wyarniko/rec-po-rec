import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';

import 'session_test_support.dart';

/// A daily goal of ten words is one portion of ten: selection takes ten
/// words before learning starts, and no other portion is offered before
/// «цель выполнена». Regression: the goal used to come in portions of five,
/// and a third portion of five followed.
///
/// Twenty words of one category (artificial text, not Serbian), so new
/// words never run out before the portion is full.
final List<Word> _twenty = [
  for (var index = 0; index < 20; index++)
    Word(
      id: 'word$index',
      serbian: 'test$index',
      translation: 'перевод $index',
      frequencyRank: index,
      partOfSpeech: PartOfSpeech.noun,
      categoryIds: const ['first-words'],
    ),
];

void main() {
  late AppStore store;

  setUp(() async {
    store = AppStore(
      memoryAppServices(
        words: _twenty,
        categories: categories,
        settings: latinSettings.copyWith(dailyGoal: 10),
        clock: FixedClock(t0),
      ),
    );
    await store.load();
  });

  SessionController open([SessionMode mode = SessionMode.mixed]) =>
      SessionController(store: store, mode: mode);

  /// Swipes «начать учить» on selection until learning starts; returns how
  /// many words were taken.
  int selectUntilLearning(SessionController session, {int known = 0}) {
    var taken = 0;
    for (var i = 0; i < known; i++) {
      session.swiped(knew: true);
    }
    while (session.newWordsStage == NewWordsStage.selection) {
      session.swiped(knew: false);
      taken++;
    }

    return taken;
  }

  /// Learns the portion: «показать ещё» once on the first card, then
  /// «запомнил» on every card.
  void learnPortion(SessionController session) {
    session.swiped(knew: false);
    while (session.newWordsStage == NewWordsStage.learning &&
        !session.goalReached) {
      session.swiped(knew: true);
    }
  }

  test('the home screen offers ten new words', () {
    final plan = HomePlan.fromStore(store);

    expect(plan.freshWords, 10);
  });

  test('a goal of ten is one portion of ten, then «цель выполнена»', () {
    final session = open();
    expect(session.portion, (done: 0, total: 10));

    expect(selectUntilLearning(session), 10);
    expect(session.portion, (done: 0, total: 10));

    learnPortion(session);
    expect(session.goalReached, isTrue);
    expect(store.dailyProgress().memorized, 10);
  });

  test('words dismissed with «уже знаю» do not shrink the portion', () {
    final session = open(SessionMode.newWords);

    expect(selectUntilLearning(session, known: 3), 10);
    learnPortion(session);
    expect(session.goalReached, isTrue);
    expect(store.dailyProgress().memorized, 10);
  });

  test('leaving mid-portion brings back the rest, not five new words', () {
    final first = open();
    selectUntilLearning(first);
    for (var i = 0; i < 4; i++) {
      first.swiped(knew: true);
    }
    expect(store.dailyProgress().memorized, 4);

    final second = open();
    expect(second.newWordsStage, NewWordsStage.learning);
    expect(second.portion, (done: 0, total: 6));
    learnPortion(second);
    expect(second.goalReached, isTrue);
    expect(store.dailyProgress().memorized, 10);
  });

  test('only «ещё 5» brings five more after the goal', () {
    final session = open();
    selectUntilLearning(session);
    learnPortion(session);
    expect(session.goalReached, isTrue);

    session.continueAfterGoal();
    expect(selectUntilLearning(session), 5);
  });
}

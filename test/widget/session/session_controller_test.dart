import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';

import 'session_test_support.dart';

/// Six words of the docs in one category: a portion of five and one more.
final List<Word> _six = [
  for (final (index, serbian) in [
    'voda',
    'ruka',
    'slovo',
    'stolica',
    'ponos',
    'injekcija',
  ].indexed)
    Word(
      id: serbian,
      serbian: serbian,
      translation: 'перевод $index',
      frequencyRank: index,
      partOfSpeech: PartOfSpeech.noun,
      categoryIds: const ['first-words'],
    ),
];

Future<SessionController> _controller({
  List<Word> words = const [voda, ruka],
  int dailyGoal = 10,
  List<CardProgress> progress = const [],
}) async {
  final services = memoryAppServices(
    words: words,
    categories: categories,
    settings: latinSettings.copyWith(dailyGoal: dailyGoal),
    clock: FixedClock(t0),
  );
  await services.progress.save(progress);
  final store = AppStore(services);
  await store.load();

  return SessionController(store: store, mode: SessionMode.newWords);
}

void main() {
  group('SessionController', () {
    test('a goal of six words is learned as one portion of six', () async {
      final session = await _controller(words: _six, dailyGoal: 6);
      expect(session.portion, (done: 0, total: 6));

      for (var i = 0; i < 5; i++) {
        session.swiped(knew: false);
      }
      expect(session.newWordsStage, NewWordsStage.selection);
      session.swiped(knew: false);
      expect(session.newWordsStage, NewWordsStage.learning);
      expect(session.portion, (done: 0, total: 6));
    });

    test('counts the portion through selection and learning', () async {
      final session = await _controller(words: _six, dailyGoal: 5);
      expect(session.portion, (done: 0, total: 5));

      for (var i = 0; i < 5; i++) {
        session.swiped(knew: false);
      }
      expect(session.newWordsStage, NewWordsStage.learning);
      expect(session.portion, (done: 0, total: 5));

      session.swiped(knew: false);
      expect(session.portion, (done: 0, total: 5));
      session.swiped(knew: true);
      expect(session.portion, (done: 1, total: 5));

      while (session.newWordsStage == NewWordsStage.learning) {
        session.swiped(knew: true);
      }
      expect(session.portion, (done: 0, total: 1));
      session.swiped(knew: false);
      expect(session.portion, (done: 0, total: 1));
      expect(session.newWordsStage, NewWordsStage.learning);
    });

    test('undo puts back the answer and the portion count', () async {
      final session = await _controller();
      session
        ..swiped(knew: false)
        ..swiped(knew: false)
        ..chooseMode(AnswerMode.reveal);
      expect(session.answer.revealed, isTrue);
      final serial = session.serial;

      session.swiped(knew: true);
      expect(session.portion, (done: 1, total: 2));
      expect(session.answer.revealed, isFalse);

      expect(session.undo(), isTrue);
      expect(session.serial, greaterThan(serial));
      expect(session.answer.revealed, isTrue);
      expect(session.portion, (done: 0, total: 2));
      expect(session.store.stateOf('voda'), LearningState.learning);
    });

    test('the goal is reached once, again after «ещё 5»', () async {
      final session = await _controller(words: _six, dailyGoal: 1);
      // A goal of one word is a portion of one.
      session
        ..swiped(knew: false)
        ..swiped(knew: true);
      expect(session.goalReached, isTrue);
      session.continueAfterGoal();
      expect(session.goalReached, isFalse);

      // «Ещё 5»: the next portion takes the five other words.
      for (var i = 0; i < 5; i++) {
        session.swiped(knew: false);
      }
      expect(session.portion, (done: 0, total: 5));
      for (var i = 0; i < 4; i++) {
        session.swiped(knew: true);
        expect(session.goalReached, isFalse);
      }
      session.swiped(knew: true);
      expect(session.goalReached, isTrue);
    });

    test('a false friend refuses «уже знаю» until revealed', () async {
      final session = await _controller(words: const [slovo]);

      expect(session.allows(knew: true), isFalse);
      expect(session.allows(knew: false), isTrue);
      session.refuse();
      expect(session.answer.blocked, isTrue);

      session.reveal();
      expect(session.allows(knew: true), isTrue);
    });

    test('a closed learning card is graded only once it is open', () async {
      final session = await _controller(
        progress: [learning(voda), learning(ruka)],
      );

      expect(session.allows(knew: true), isFalse);
      expect(session.allows(knew: false), isFalse);
      // A refused swipe opens the card instead of grading it.
      session.refuse();
      expect(session.answer.revealed, isTrue);
      expect(session.allows(knew: true), isTrue);
      expect(session.allows(knew: false), isTrue);
    });

    test('the way of answering is remembered for the next card', () async {
      final session = await _controller(
        progress: [learning(voda), learning(ruka)],
      );
      expect(session.answer.mode, isNull);

      session.chooseMode(AnswerMode.choices);
      expect(session.store.settings.answerMode, AnswerMode.choices);
      session
        ..reveal()
        ..swiped(knew: true);

      expect(session.answer.mode, AnswerMode.choices);
      expect(session.answer.isChoosing, isTrue);
      expect(session.answer.options, contains(ruka));
    });

    test('the last swipe is named until it is undone', () async {
      final session = await _controller();
      expect(session.lastSwipe, isNull);

      session.swiped(knew: false);
      expect(session.lastSwipe?.card.word, voda);
      expect(session.lastSwipe?.knew, isFalse);

      session.undo();
      expect(session.lastSwipe, isNull);
    });

    test('the hint about swipes waits for «Понятно»', () async {
      final session = await _controller();
      await session.store.updateSettings(
        session.store.settings.copyWith(gestureHintShown: false),
      );
      expect(session.showsGestureHint, isTrue);

      session.dismissGestureHint();

      expect(session.showsGestureHint, isFalse);
      expect(session.store.settings.gestureHintShown, isTrue);
    });
  });
}

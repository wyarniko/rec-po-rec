import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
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
}) async {
  final store = AppStore(
    memoryAppServices(
      words: words,
      categories: categories,
      settings: latinSettings.copyWith(dailyGoal: dailyGoal),
      clock: FixedClock(t0),
    ),
  );
  await store.load();

  return SessionController(store: store, mode: SessionMode.newWords);
}

void main() {
  group('SessionController', () {
    test('counts the portion through selection and learning', () async {
      final session = await _controller(words: _six);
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
      for (var i = 0; i < 5; i++) {
        session.swiped(knew: false);
      }

      session.swiped(knew: true);
      expect(session.goalReached, isTrue);
      session.continueAfterGoal();
      expect(session.goalReached, isFalse);

      for (var i = 0; i < 4; i++) {
        session.swiped(knew: true);
        expect(session.goalReached, isFalse);
      }
      // The sixth word: five more after «ещё 5».
      session.swiped(knew: false);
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
  });
}

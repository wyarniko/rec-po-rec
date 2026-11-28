import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';
import 'session_test_support.dart';

void main() {
  final dueVoda = reviewingCard(
    production(voda),
    dueAt: t0,
    reviewNumber: 2,
    interval: const Duration(hours: 3),
  );

  group('modes', () {
    test('new words: selection of the first candidate', () {
      final engine = session(candidates: [ruka, ponos], due: [dueVoda]);

      expect(engine.activeTab, SessionTab.newWords);
      expect(engine.newWordsStage, NewWordsStage.selection);
      expect(engine.current?.word, ruka);
      expect(engine.current?.phase, LearningPhase.selection);
      // Due cards stay out of a new-words session.
      expect(engine.hasNothingToReview, true);
      expect(engine.cardOf(SessionTab.review), isNull);
    });

    test('review: the first due card with its review number', () {
      final engine = session(
        mode: SessionMode.review,
        candidates: [ruka],
        due: [dueVoda],
        words: [voda],
      );

      expect(engine.activeTab, SessionTab.review);
      expect(engine.current?.word, voda);
      expect(engine.current?.phase, LearningPhase.review);
      expect(engine.current?.direction, Direction.production);
      expect(engine.current?.reviewNumber, 2);
      // New words stay out of a review session.
      expect(engine.hasNoNewWords, true);
    });

    test('mixed: everything due first, then new words', () {
      final engine = session(
        mode: SessionMode.mixed,
        candidates: [ruka],
        due: [dueVoda],
        words: [voda],
      );

      expect(engine.activeTab, SessionTab.review);
      engine.answer(knew: true, now: t0);

      expect(engine.activeTab, SessionTab.newWords);
      expect(engine.current?.word, ruka);
    });

    test('mixed without due cards opens on new words', () {
      final engine = session(mode: SessionMode.mixed, candidates: [ruka]);

      expect(engine.activeTab, SessionTab.newWords);
    });

    test('mixed without new words stays on the empty review tab', () {
      final engine = session(
        mode: SessionMode.mixed,
        due: [dueVoda],
        words: [voda],
      );
      engine.answer(knew: true, now: t0);

      expect(engine.activeTab, SessionTab.review);
      expect(engine.hasNothingToReview, true);
    });

    test('due cards of unknown words are left out', () {
      final engine = session(mode: SessionMode.review, due: [dueVoda]);

      expect(engine.hasNothingToReview, true);
    });
  });

  group('tabs', () {
    test('show their counts', () {
      final engine = session(
        mode: SessionMode.mixed,
        candidates: [ruka, ponos, slovo],
        due: [dueVoda],
        words: [voda],
      );

      expect(engine.countOf(SessionTab.newWords), 3);
      expect(engine.countOf(SessionTab.review), 1);
      expect(engine.selectionLeft, 3);
      expect(engine.reviewLeft, 1);
    });

    test('keep their own card when switching', () {
      final engine = session(
        mode: SessionMode.mixed,
        candidates: [ruka, ponos],
        due: [dueVoda],
        words: [voda],
      );

      engine.switchTab(SessionTab.newWords);
      expect(engine.current?.word, ruka);
      engine.answer(knew: true, now: t0);
      expect(engine.current?.word, ponos);

      engine.switchTab(SessionTab.review);
      expect(engine.activeTab, SessionTab.review);
      expect(engine.current?.word, voda);
    });
  });

  group('empty states', () {
    test('«новых слов нет» without candidates', () {
      final engine = session();

      expect(engine.hasNoNewWords, true);
      expect(engine.newWordsStage, NewWordsStage.empty);
      expect(engine.current, isNull);
      expect(engine.countOf(SessionTab.newWords), 0);
    });

    test('«повторять нечего» tells when the next card is due', () {
      final later = reviewingCard(
        production(ruka),
        dueAt: t0.add(const Duration(days: 2)),
      );
      final engine = session(
        mode: SessionMode.review,
        progress: {later.key: later},
      );

      expect(engine.hasNothingToReview, true);
      expect(engine.nextDueAt(t0), later.dueAt);
    });

    test('the next due time includes cards answered in this session', () {
      final engine = session(candidates: [ruka]);
      engine.answer(knew: false, now: t0);
      engine.answer(knew: true, now: t0);

      expect(engine.nextDueAt(t0), t0.add(const Duration(minutes: 30)));
    });

    test('no next due time when nothing is on review', () {
      expect(session(mode: SessionMode.review).nextDueAt(t0), isNull);
    });

    test('answering an empty tab is an error', () {
      expect(() => session().answer(knew: true, now: t0), throwsStateError);
    });
  });
}

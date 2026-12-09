import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);

  AnswerLogEntry memorized(CardKey card, DateTime at) => AnswerLogEntry(
    at: at,
    card: card,
    phase: LearningPhase.learning,
    knew: true,
    stateBefore: LearningState.learning,
    stateAfter: LearningState.reviewing,
  );

  List<AnswerLogEntry> memorizedToday(int count) => [
    for (final word in artificialWords(count))
      memorized(production(word), now.subtract(const Duration(hours: 1))),
  ];

  group('fromLog', () {
    test('counts words memorized since local midnight', () {
      final log = [
        memorized(production(voda), DateTime(2026, 11, 27, 23, 59)),
        memorized(production(ruka), DateTime(2026, 11, 28)),
        memorized(production(ponos), DateTime(2026, 11, 28, 14)),
      ];

      final progress = DailyProgress.fromLog(log, now: now, goal: 10);

      expect(progress.memorized, 2);
    });

    test('a word memorized in both directions counts once', () {
      final at = now.subtract(const Duration(minutes: 5));
      final log = [
        memorized(production(voda), at),
        memorized(recognition(voda), at),
      ];

      expect(DailyProgress.fromLog(log, now: now, goal: 10).memorized, 1);
    });

    test('other answers do not count', () {
      final at = now.subtract(const Duration(minutes: 5));
      final log = [
        AnswerLogEntry(
          at: at,
          card: production(voda),
          phase: LearningPhase.learning,
          knew: false,
          stateBefore: LearningState.learning,
          stateAfter: LearningState.learning,
        ),
        AnswerLogEntry(
          at: at,
          card: production(ruka),
          phase: LearningPhase.selection,
          knew: false,
          stateBefore: LearningState.newWord,
          stateAfter: LearningState.learning,
        ),
        AnswerLogEntry(
          at: at,
          card: production(ponos),
          phase: LearningPhase.review,
          knew: true,
          stateBefore: LearningState.reviewing,
          stateAfter: LearningState.reviewing,
        ),
      ];

      expect(DailyProgress.fromLog(log, now: now, goal: 10).memorized, 0);
    });
  });

  group('goal', () {
    test('is reached at the daily goal', () {
      final before = DailyProgress.fromLog(
        memorizedToday(9),
        now: now,
        goal: 10,
      );
      final reached = DailyProgress.fromLog(
        memorizedToday(10),
        now: now,
        goal: 10,
      );

      expect(before.goalReached, false);
      expect(before.remaining, 1);
      expect(reached.goalReached, true);
      expect(reached.targetReached, true);
      expect(reached.remaining, 0);
    });

    test('«ещё 5» raises the target by five each time', () {
      final reached = DailyProgress.fromLog(
        memorizedToday(12),
        now: now,
        goal: 10,
      );
      final more = reached.withExtraPortion();
      final evenMore = more.withExtraPortion();

      expect(more.target, 15);
      expect(more.goalReached, true);
      expect(more.targetReached, false);
      expect(more.remaining, 3);
      expect(evenMore.target, 20);
      expect(
        DailyProgress.fromLog(
          memorizedToday(15),
          now: now,
          goal: 10,
          extraPortions: 1,
        ).targetReached,
        true,
      );
    });
  });

  group('portion', () {
    test('takes every word left to the goal at once', () {
      expect(const DailyProgress(memorized: 0, goal: 10).portionSize, 10);
      expect(const DailyProgress(memorized: 3, goal: 10).portionSize, 7);
    });

    test('is five words once the target is reached', () {
      const reached = DailyProgress(memorized: 10, goal: 10);

      expect(reached.portionSize, 5);
      expect(reached.withExtraPortion().portionSize, 5);
    });
  });

  group('overload', () {
    test('starts at 30 new words a day', () {
      final below = DailyProgress.fromLog(
        memorizedToday(29),
        now: now,
        goal: 10,
      );
      final at = DailyProgress.fromLog(memorizedToday(30), now: now, goal: 10);

      expect(below.isOverloaded, false);
      expect(at.isOverloaded, true);
    });

    test('is warned about once a day', () {
      final at = DailyProgress.fromLog(memorizedToday(31), now: now, goal: 10);

      expect(at.shouldWarnOverload(warnedToday: false), true);
      expect(at.shouldWarnOverload(warnedToday: true), false);
    });
  });
}

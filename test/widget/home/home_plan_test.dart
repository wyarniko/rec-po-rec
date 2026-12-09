import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/home/home_stage.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/home/time_until.dart';

const _goalLeft = DailyProgress(memorized: 2, goal: 10);
const _goalMet = DailyProgress(memorized: 10, goal: 10);

HomePlan _plan({
  int due = 0,
  int fresh = 0,
  int learning = 0,
  DailyProgress progress = _goalLeft,
  bool firstDay = false,
}) => HomePlan(
  review: ReviewOutlook(dueWords: due),
  newWords: fresh,
  progress: progress,
  learningWords: learning,
  firstDay: firstDay,
);

void main() {
  test('the plan names the parts in the order the session shows them', () {
    expect(
      _plan(due: 18, fresh: 52).headline,
      '18 слов на повторение, затем 8 новых',
    );
    expect(_plan(fresh: 3).headline, '3 новых слова');
    expect(_plan(fresh: 1).headline, '1 новое слово');
    expect(_plan(due: 2).headline, '2 слова на повторение');
    expect(
      _plan(due: 1, learning: 2, fresh: 1).headline,
      '1 слово на повторение, затем 2 слова на заучивание и 1 новое',
    );
  });

  test('new words are all the words left to the goal', () {
    expect(_plan(fresh: 52).freshWords, 8);
    expect(
      _plan(
        fresh: 52,
        progress: const DailyProgress(memorized: 0, goal: 10),
      ).freshWords,
      10,
    );
    expect(_plan(fresh: 3).freshWords, 3);
  });

  test('once the goal is met new words leave the plan', () {
    final plan = _plan(due: 4, fresh: 30, progress: _goalMet);

    expect(plan.headline, '4 слова на повторение');
    expect(plan.stage, HomeStage.today);
    expect(plan.offersParts, isTrue);
  });

  test('nothing to review or learn is «на сегодня всё»', () {
    expect(_plan(fresh: 30, progress: _goalMet).stage, HomeStage.done);
    expect(_plan().stage, HomeStage.done);
    expect(_plan(fresh: 1).stage, HomeStage.today);
    expect(_plan(learning: 1, progress: _goalMet).stage, HomeStage.today);
  });

  test('the first day wins over everything else', () {
    expect(_plan(fresh: 30, firstDay: true).stage, HomeStage.firstDay);
    expect(_plan(firstDay: true).stage, HomeStage.firstDay);
  });

  test('«Только …» buttons need both parts of the session', () {
    expect(_plan(due: 3, fresh: 5).offersParts, isTrue);
    expect(_plan(due: 3, learning: 1).offersParts, isTrue);
    expect(_plan(due: 3).offersParts, isFalse);
    expect(_plan(fresh: 5).offersParts, isFalse);
  });

  test('«Ещё 5» takes at most the new words left', () {
    expect(_plan(fresh: 30).extraWords, 5);
    expect(_plan(fresh: 2).extraWords, 2);
    expect(_plan().extraWords, 0);
  });

  test('the clock time is rounded and dated when far', () {
    final now = DateTime(2026, 11, 28, 10);

    expect(aroundTimeText(DateTime(2026, 11, 28, 13), now), 'около 13:00');
    expect(aroundTimeText(DateTime(2026, 11, 28, 13, 7), now), 'около 13:10');
    expect(
      aroundTimeText(DateTime(2026, 11, 28, 23, 58), now),
      'завтра около 0:00',
    );
    expect(
      aroundTimeText(DateTime(2026, 11, 29, 9, 30), now),
      'завтра около 9:30',
    );
    expect(aroundTimeText(DateTime(2026, 11, 30, 9), now), '30 ноября');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/scheduler.dart';
import 'package:rec_po_rec/domain/learning/scheduler_config.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  const scheduler = Scheduler();
  final key = production(voda);
  final fresh = CardProgress.fresh(key);

  CardProgress card({
    required int reviewNumber,
    required Duration interval,
    double ease = 2.5,
    DateTime? answeredAt,
  }) {
    final last = answeredAt ?? t0;

    return CardProgress(
      key: key,
      state: LearningState.reviewing,
      reviewNumber: reviewNumber,
      ease: ease,
      interval: interval,
      dueAt: last.add(interval),
      lastAnsweredAt: last,
    );
  }

  group('selection and learning', () {
    test('«начать учить» starts learning with a clean schedule', () {
      final familiar = scheduler.markFamiliar(fresh, t0);

      for (final start in [fresh, familiar]) {
        final learning = scheduler.startLearning(start, t0);

        expect(learning.state, LearningState.learning);
        expect(learning.reviewNumber, 0);
        expect(learning.ease, 2.5);
        expect(learning.dueAt, isNull);
        expect(learning.interval, isNull);
      }
    });

    test('«уже знаю» makes a new card familiar, never due', () {
      final familiar = scheduler.markFamiliar(fresh, t0);

      expect(familiar.state, LearningState.familiar);
      expect(familiar.dueAt, isNull);
      expect(familiar.key, key);
    });

    test('«запомнил» puts the card on review 1 in 30 minutes', () {
      final memorized = scheduler.memorize(
        scheduler.startLearning(fresh, t0),
        t0,
      );

      expect(memorized.state, LearningState.reviewing);
      expect(memorized.reviewNumber, 1);
      expect(memorized.interval, const Duration(minutes: 30));
      expect(memorized.dueAt, t0.add(const Duration(minutes: 30)));
      expect(memorized.ease, 2.5);
    });
  });

  group('recalled', () {
    test('a path without mistakes takes six reviews in about three months', () {
      var progress = scheduler.memorize(scheduler.startLearning(fresh, t0), t0);
      final intervals = <Duration>[];
      var reviews = 0;
      while (progress.state == LearningState.reviewing) {
        intervals.add(progress.interval!);
        progress = scheduler.recalled(progress, progress.dueAt!);
        reviews += 1;
      }

      expect(progress.state, LearningState.mastered);
      expect(reviews, 6);
      expect(intervals.take(4), const [
        Duration(minutes: 30),
        Duration(hours: 3),
        Duration(days: 1),
        Duration(days: 5),
      ]);
      expect(intervals[4].inDays, inInclusiveRange(14, 21));
      expect(intervals[5], const Duration(days: 60));
      final total = intervals.fold(Duration.zero, (sum, step) => sum + step);
      expect(total.inDays, inInclusiveRange(75, 95));
    });

    test('every «вспомнил» raises the ease factor by 0.25', () {
      final recalled = scheduler.recalled(
        card(reviewNumber: 1, interval: const Duration(minutes: 30)),
        t0.add(const Duration(minutes: 30)),
      );

      expect(recalled.ease, 2.75);
      expect(recalled.reviewNumber, 2);
      expect(recalled.interval, const Duration(hours: 3));
    });

    test('the ease factor stops at 4.25', () {
      final recalled = scheduler.recalled(
        card(reviewNumber: 2, interval: const Duration(hours: 3), ease: 4.2),
        t0.add(const Duration(hours: 3)),
      );

      expect(recalled.ease, 4.25);
    });

    test('from review 5 the interval is the elapsed time × ease', () {
      // Review 4 was scheduled for 5 days but answered after 8.
      final now = t0.add(const Duration(days: 8));
      final recalled = scheduler.recalled(
        card(reviewNumber: 4, interval: const Duration(days: 5), ease: 2),
        now,
      );

      expect(recalled.reviewNumber, 5);
      expect(recalled.ease, 2.25);
      expect(recalled.interval, const Duration(days: 18));
      expect(recalled.dueAt, now.add(const Duration(days: 18)));
      expect(recalled.lastAnsweredAt, now);
    });

    test('no interval is longer than the threshold', () {
      final recalled = scheduler.recalled(
        card(reviewNumber: 5, interval: const Duration(days: 40), ease: 3),
        t0.add(const Duration(days: 40)),
      );

      expect(recalled.interval, const Duration(days: 60));
      expect(recalled.state, LearningState.reviewing);
    });

    test('an interval within 8 % of the threshold becomes the threshold', () {
      // 16 days × 3.5 = 56 days: 4 days short, less than 8 % of 60.
      final near = scheduler.recalled(
        card(reviewNumber: 5, interval: const Duration(days: 16), ease: 3.25),
        t0.add(const Duration(days: 16)),
      );
      // 22 days × 2.5 = 55 days: 5 days short, more than 8 % of 60.
      final far = scheduler.recalled(
        card(reviewNumber: 5, interval: const Duration(days: 22), ease: 2.25),
        t0.add(const Duration(days: 22)),
      );

      expect(near.interval, const Duration(days: 60));
      expect(far.interval, const Duration(days: 55));
    });

    test('recalled on a review scheduled with the threshold → mastered', () {
      final mastered = scheduler.recalled(
        card(reviewNumber: 6, interval: const Duration(days: 60)),
        t0.add(const Duration(days: 60)),
      );

      expect(mastered.state, LearningState.mastered);
      expect(mastered.dueAt, isNull);
    });

    test('the mastery threshold comes from settings', () {
      const settings = AppSettings(masteryThresholdDays: 30);
      final custom = Scheduler(SchedulerConfig.fromSettings(settings));

      final capped = custom.recalled(
        card(reviewNumber: 5, interval: const Duration(days: 17), ease: 3.5),
        t0.add(const Duration(days: 17)),
      );
      final mastered = custom.recalled(capped, capped.dueAt!);
      // A card scheduled before the threshold was lowered is mastered too.
      final earlier = custom.recalled(
        card(reviewNumber: 6, interval: const Duration(days: 60)),
        t0.add(const Duration(days: 60)),
      );

      expect(capped.interval, const Duration(days: 30));
      expect(mastered.state, LearningState.mastered);
      expect(earlier.state, LearningState.mastered);
    });
  });

  group('forgot', () {
    const fixed = [
      Duration(minutes: 30),
      Duration(hours: 3),
      Duration(days: 1),
      Duration(days: 5),
    ];

    for (var number = 1; number <= 4; number++) {
      test('on review $number keeps the number and the interval', () {
        final interval = fixed[number - 1];
        final now = t0.add(interval);
        final forgot = scheduler.forgot(
          card(reviewNumber: number, interval: interval),
          now,
        );

        expect(forgot.state, LearningState.reviewing);
        expect(forgot.reviewNumber, number);
        expect(forgot.interval, interval);
        expect(forgot.dueAt, now.add(interval));
        expect(forgot.ease, 2.0);
      });
    }

    test('from review 5 the interval uses the lowered ease factor', () {
      final now = t0.add(const Duration(days: 18));
      final forgot = scheduler.forgot(
        card(reviewNumber: 5, interval: const Duration(days: 18)),
        now,
      );

      expect(forgot.reviewNumber, 5);
      expect(forgot.ease, 2.0);
      expect(forgot.interval, const Duration(days: 36));
      expect(forgot.dueAt, now.add(const Duration(days: 36)));
    });

    test('is shorter than «вспомнил» would give', () {
      final due = card(reviewNumber: 5, interval: const Duration(days: 10));
      final now = due.dueAt!;

      expect(
        scheduler.forgot(due, now).interval,
        lessThan(scheduler.recalled(due, now).interval!),
      );
    });

    test('the ease factor stops at 1.25', () {
      final low = scheduler.forgot(
        card(reviewNumber: 2, interval: const Duration(hours: 3), ease: 1.5),
        t0.add(const Duration(hours: 3)),
      );
      final lowest = scheduler.forgot(low, low.dueAt!);

      expect(low.ease, 1.25);
      expect(lowest.ease, 1.25);
    });

    test('on the threshold review the card stays on review', () {
      final forgot = scheduler.forgot(
        card(reviewNumber: 6, interval: const Duration(days: 60)),
        t0.add(const Duration(days: 60)),
      );

      expect(forgot.state, LearningState.reviewing);
      expect(forgot.reviewNumber, 6);
    });
  });

  group('second direction', () {
    test('goes straight to review after one day', () {
      final added = scheduler.addSecondDirection(
        CardProgress.fresh(recognition(voda)),
        t0,
      );

      expect(added.state, LearningState.reviewing);
      expect(added.interval, const Duration(days: 1));
      expect(added.dueAt, t0.add(const Duration(days: 1)));
      expect(added.key, recognition(voda));
    });

    test('continues with the next fixed interval', () {
      final added = scheduler.addSecondDirection(
        CardProgress.fresh(recognition(voda)),
        t0,
      );
      final recalled = scheduler.recalled(added, added.dueAt!);

      expect(recalled.interval, const Duration(days: 5));
    });
  });
}

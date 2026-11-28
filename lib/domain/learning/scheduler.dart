import 'package:rec_po_rec/domain/learning/scheduler_config.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Moves a card between learning states and schedules its reviews.
///
/// Every method is pure: it returns a new [CardProgress] and leaves the
/// given one untouched. Rules: `docs/product/learning.md` («Путь слова»,
/// «Интервалы»).
///
/// - Reviews 1–4 come after the fixed intervals of [SchedulerConfig]
///   (30 minutes, 3 hours, 1 day, 5 days).
/// - From review 5 on, the interval is the time that really passed since the
///   previous review times the ease factor.
/// - No interval is longer than the mastery threshold; one that falls short
///   of it by less than 8 % becomes the threshold.
/// - A card recalled on a review scheduled with the threshold is mastered.
class Scheduler {
  const new([this.config = const SchedulerConfig()]);

  final SchedulerConfig config;

  /// «Начать учить»: a new or familiar card starts learning with a clean
  /// schedule and the initial ease factor.
  CardProgress startLearning(CardProgress card, DateTime now) {
    return card.copyWith(
      state: LearningState.learning,
      reviewNumber: 0,
      ease: config.initialEase,
      lastAnsweredAt: now,
      clearSchedule: true,
    );
  }

  /// «Уже знаю» on selection: a new card becomes familiar and never comes
  /// to review.
  CardProgress markFamiliar(CardProgress card, DateTime now) {
    return card.copyWith(
      state: LearningState.familiar,
      lastAnsweredAt: now,
      clearSchedule: true,
    );
  }

  /// «Запомнил»: a learning card goes to review; review 1 comes after the
  /// first fixed interval (30 minutes).
  CardProgress memorize(CardProgress card, DateTime now) {
    return _schedule(card, reviewNumber: 1, ease: card.ease, now: now);
  }

  /// «Вспомнил» on review.
  ///
  /// The ease factor grows by [SchedulerConfig.easeBonus] and the card moves
  /// to the next review. A card whose review was scheduled with the mastery
  /// threshold (or longer, if the threshold was lowered) becomes mastered.
  CardProgress recalled(CardProgress card, DateTime now) {
    final ease = config.clampEase(card.ease + config.easeBonus);
    final nextNumber = card.reviewNumber + 1;
    if (_reachedThreshold(card)) {
      return card.copyWith(
        state: LearningState.mastered,
        reviewNumber: nextNumber,
        ease: ease,
        lastAnsweredAt: now,
        clearSchedule: true,
      );
    }

    return _schedule(card, reviewNumber: nextNumber, ease: ease, now: now);
  }

  /// «Не вспомнил» on review.
  ///
  /// The review number stays, the ease factor drops by
  /// [SchedulerConfig.easePenalty]. On reviews 1–4 the same fixed interval
  /// repeats; later the interval is computed with the lowered ease factor.
  /// [CardProgress.dueAt] is set by the new interval; keeping the card in the
  /// session until it is recalled is up to the session.
  CardProgress forgot(CardProgress card, DateTime now) {
    final ease = config.clampEase(card.ease - config.easePenalty);

    return _schedule(
      card,
      reviewNumber: card.reviewNumber,
      ease: ease,
      now: now,
    );
  }

  /// The card of a direction enabled later, for a word already memorized in
  /// another direction: it skips learning and goes straight to review after
  /// one day (review [SchedulerConfig.secondDirectionReviewNumber]).
  CardProgress addSecondDirection(CardProgress card, DateTime now) {
    final reviewNumber = config.secondDirectionReviewNumber;
    final fixed = config.fixedInterval(reviewNumber);
    final interval = _limit(fixed ?? const Duration(days: 1));

    return card.copyWith(
      state: LearningState.reviewing,
      reviewNumber: reviewNumber,
      interval: interval,
      dueAt: now.add(interval),
    );
  }

  CardProgress _schedule(
    CardProgress card, {
    required int reviewNumber,
    required double ease,
    required DateTime now,
  }) {
    final computed =
        config.fixedInterval(reviewNumber) ?? _elapsed(card, now) * ease;
    final interval = _limit(computed);

    return card.copyWith(
      state: LearningState.reviewing,
      reviewNumber: reviewNumber,
      ease: ease,
      interval: interval,
      dueAt: now.add(interval),
      lastAnsweredAt: now,
    );
  }

  /// Time that really passed since the previous review; the scheduled
  /// interval when the card has no answer time.
  Duration _elapsed(CardProgress card, DateTime now) {
    final last = card.lastAnsweredAt;
    if (last == null) return card.interval ?? Duration.zero;
    final elapsed = now.difference(last);

    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  Duration _limit(Duration interval) {
    final threshold = config.masteryThreshold;
    final shortfall = threshold - interval;

    return shortfall < threshold * config.thresholdSnap ? threshold : interval;
  }

  bool _reachedThreshold(CardProgress card) {
    final interval = card.interval;

    return interval != null && interval >= config.masteryThreshold;
  }
}

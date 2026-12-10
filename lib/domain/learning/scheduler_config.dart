import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// Parameters of the `Scheduler`: intervals, the ease factor and the
/// mastery threshold. Defaults follow `docs/product/learning.md`
/// («Интервалы»).
@immutable
class SchedulerConfig {
  const new({
    this.fixedIntervals = defaultFixedIntervals,
    this.initialEase = CardProgress.initialEase,
    this.easeBonus = 0.25,
    this.easePenalty = 0.5,
    this.minEase = 1.25,
    this.maxEase = 4.25,
    this.masteryThreshold = const Duration(days: defaultMasteryDays),
    this.thresholdSnap = 0.08,
    this.secondDirectionReviewNumber = 3,
    this.formsUnlockInterval = const Duration(days: 5),
  });

  /// The configuration for the mastery threshold chosen in [settings].
  new fromSettings(AppSettings settings)
    : this(masteryThreshold: settings.masteryThreshold);

  /// Intervals before reviews 1–4: 30 minutes after memorizing, 3 hours,
  /// 1 day, 5 days.
  static const defaultFixedIntervals = [
    Duration(minutes: 30),
    Duration(hours: 3),
    Duration(days: 1),
    Duration(days: 5),
  ];

  static const defaultMasteryDays = 60;

  /// Interval before review N is `fixedIntervals[N - 1]` while N is within
  /// the list; later intervals grow by the ease factor.
  final List<Duration> fixedIntervals;

  /// Ease factor of a card that starts learning.
  final double initialEase;

  /// Added to the ease factor for every «вспомнил».
  final double easeBonus;

  /// Taken from the ease factor for every «не вспомнил».
  final double easePenalty;

  final double minEase;

  final double maxEase;

  /// «Порог освоения»: no interval is longer, and a card that passes a
  /// review scheduled with this interval is mastered.
  final Duration masteryThreshold;

  /// A computed interval closer to [masteryThreshold] than this share of
  /// it becomes the threshold itself.
  final double thresholdSnap;

  /// Review number given to the card of a direction enabled later for an
  /// already memorized word; its interval is the fixed one of that review
  /// (1 day by default).
  final int secondDirectionReviewNumber;

  /// The forms of a word open once its interval reaches this in every
  /// enabled direction (ADR 0004, decision 4).
  final Duration formsUnlockInterval;

  /// Fixed interval before review [reviewNumber], or `null` when the
  /// interval is computed from the ease factor.
  Duration? fixedInterval(int reviewNumber) {
    final index = reviewNumber - 1;

    return index >= 0 && index < fixedIntervals.length
        ? fixedIntervals[index]
        : null;
  }

  /// [ease] kept within [minEase]–[maxEase].
  double clampEase(double ease) => ease.clamp(minEase, maxEase);
}

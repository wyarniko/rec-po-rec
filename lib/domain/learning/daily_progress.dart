import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';

/// Today's progress toward the daily goal (`docs/product/learning.md`,
/// «Цель дня и перегруз»).
///
/// There is no daily limit: reaching the goal shows «цель выполнена» with
/// «ещё 5» (each press raises the [target] by [extraPortionSize]), and
/// [overloadThreshold] new words a day bring one warning.
@immutable
class DailyProgress {
  const new({
    required this.memorized,
    required this.goal,
    this.extraPortions = 0,
  });

  /// Counts today's new words in [log]; the day starts at local midnight of
  /// [now].
  factory fromLog(
    Iterable<AnswerLogEntry> log, {
    required DateTime now,
    required int goal,
    int extraPortions = 0,
  }) {
    final dayStart = startOfLocalDay(now);
    final nextDayStart = startOfLocalDay(now, plusDays: 1);
    final words = {
      for (final entry in log)
        if (entry.memorized &&
            !entry.at.isBefore(dayStart) &&
            entry.at.isBefore(nextDayStart))
          entry.card.wordId,
    };

    return DailyProgress(
      memorized: words.length,
      goal: goal,
      extraPortions: extraPortions,
    );
  }

  /// Words added to the target by one «ещё 5».
  static const extraPortionSize = 5;

  /// New words a day after which the overload warning is shown once.
  static const overloadThreshold = 30;

  /// New words memorized today ([AnswerLogEntry.memorized]); with both
  /// directions a word counts once.
  final int memorized;

  /// «Цель дня» from settings.
  final int goal;

  /// How many times «ещё 5» was pressed today.
  final int extraPortions;

  /// The goal raised by every «ещё 5».
  int get target => goal + extraPortionSize * extraPortions;

  bool get goalReached => memorized >= goal;

  /// The goal and every «ещё 5» are done: time for «цель выполнена».
  bool get targetReached => memorized >= target;

  /// Words left to the [target].
  int get remaining => max(0, target - memorized);

  /// Words in the next portion: all the words left to the [target] at
  /// once, or [extraPortionSize] once it is reached.
  int get portionSize => remaining > 0 ? remaining : extraPortionSize;

  bool get isOverloaded => memorized >= overloadThreshold;

  /// Whether to show the overload warning; it is shown once a day, so the
  /// caller passes whether it was already shown today.
  bool shouldWarnOverload({required bool warnedToday}) =>
      isOverloaded && !warnedToday;

  /// Progress after «ещё 5».
  DailyProgress withExtraPortion() => DailyProgress(
    memorized: memorized,
    goal: goal,
    extraPortions: extraPortions + 1,
  );
}

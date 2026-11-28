import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// «Серия»: days in a row with practice (`docs/product/learning.md`,
/// «Серия»).
///
/// A day counts when it has at least one answer in learning or review;
/// selection does not count. Days change at local midnight.
@immutable
class Streak {
  const new({
    required this.current,
    required this.best,
    required this.practicedToday,
  });

  /// Reads the streak from the whole [log] as of [now].
  factory fromLog(Iterable<AnswerLogEntry> log, {required DateTime now}) {
    final today = localDayNumber(now);
    final days = {
      for (final entry in log)
        if (_counts(entry)) localDayNumber(entry.at),
    }..removeWhere((day) => day > today);
    final practicedToday = days.contains(today);

    return Streak(
      current: _runEndingAt(days, practicedToday ? today : today - 1),
      best: _longestRun(days),
      practicedToday: practicedToday,
    );
  }

  /// Days in a row ending today. While today has no answer yet, the streak
  /// ending yesterday is still alive and counts.
  final int current;

  /// The longest streak in the log, «рекорд».
  final int best;

  /// Today already counts toward the streak.
  final bool practicedToday;

  static bool _counts(AnswerLogEntry entry) =>
      entry.phase == LearningPhase.learning ||
      entry.phase == LearningPhase.review;

  static int _runEndingAt(Set<int> days, int lastDay) {
    var length = 0;
    while (days.contains(lastDay - length)) {
      length += 1;
    }

    return length;
  }

  static int _longestRun(Set<int> days) {
    var best = 0;
    for (final day in days) {
      // Only a day without a day before it starts a run.
      if (!days.contains(day - 1)) best = max(best, _runStartingAt(days, day));
    }

    return best;
  }

  static int _runStartingAt(Set<int> days, int firstDay) {
    var length = 0;
    while (days.contains(firstDay + length)) {
      length += 1;
    }

    return length;
  }
}

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Reviews coming on each of the next days, by [CardProgress.dueAt]; days
/// change at local midnight.
@immutable
class ReviewForecast {
  const new(this.perDay);

  /// Forecast for [days] days starting today, from the cards on review.
  factory fromProgress(
    Iterable<CardProgress> cards, {
    required DateTime now,
    int days = 7,
  }) {
    final counts = List.filled(days, 0);
    final today = localDayNumber(now);
    for (final card in cards) {
      final dueAt = card.dueAt;
      if (card.state != LearningState.reviewing || dueAt == null) continue;
      // Overdue cards are reviewed today.
      final index = max(0, localDayNumber(dueAt) - today);
      if (index < days) counts[index] += 1;
    }

    return ReviewForecast(List.unmodifiable(counts));
  }

  /// Reviews due on each day: index 0 is today, overdue cards included.
  final List<int> perDay;

  int get today => perDay.isEmpty ? 0 : perDay.first;

  int get tomorrow => perDay.length > 1 ? perDay[1] : 0;

  /// Reviews waiting by the end of tomorrow, overdue included: the number
  /// for the overload warning, since words memorized today are due today
  /// and come back tomorrow.
  int get dueByEndOfTomorrow => today + tomorrow;

  int get total => perDay.fold(0, (sum, count) => sum + count);
}

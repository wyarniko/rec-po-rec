import 'dart:math';

import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/learning/review_forecast.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Words coming to review on each of the next [days] days: like
/// [ReviewForecast.fromProgress], but the two cards of a word due on one
/// day count once, so the statistics speak of words, as the rest of the
/// app does.
ReviewForecast wordForecast(
  Iterable<CardProgress> cards, {
  required DateTime now,
  int days = 7,
}) {
  final words = List.generate(days, (_) => <String>{});
  final today = localDayNumber(now);
  for (final card in cards) {
    final dueAt = card.dueAt;
    if (card.state != LearningState.reviewing || dueAt == null) continue;
    // Overdue words are reviewed today.
    final index = max(0, localDayNumber(dueAt) - today);
    if (index < days) words[index].add(card.key.wordId);
  }

  return ReviewForecast(
    List.unmodifiable([for (final day in words) day.length]),
  );
}

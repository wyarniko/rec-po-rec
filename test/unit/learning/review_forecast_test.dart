import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/review_forecast.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);

  test('reviews per local day; overdue ones are today', () {
    final cards = [
      reviewingCard(production(voda), dueAt: DateTime(2026, 11, 25)),
      reviewingCard(production(ruka), dueAt: DateTime(2026, 11, 28, 23, 59)),
      reviewingCard(production(ponos), dueAt: DateTime(2026, 11, 29)),
      reviewingCard(production(slovo), dueAt: DateTime(2026, 11, 29, 18)),
      reviewingCard(production(stolica), dueAt: DateTime(2026, 12, 1, 9)),
      // Beyond the horizon.
      reviewingCard(production(pisati), dueAt: DateTime(2026, 12, 5)),
      // Not on review.
      CardProgress(key: production(napisati), state: LearningState.mastered),
    ];

    final forecast = ReviewForecast.fromProgress(cards, now: now, days: 5);

    expect(forecast.perDay, [2, 2, 0, 1, 0]);
    expect(forecast.today, 2);
    expect(forecast.tomorrow, 2);
    expect(forecast.dueByEndOfTomorrow, 4);
    expect(forecast.total, 5);
  });

  test('seven days by default, all empty without cards', () {
    final forecast = ReviewForecast.fromProgress(const [], now: now);

    expect(forecast.perDay, List.filled(7, 0));
    expect(forecast.tomorrow, 0);
  });
}

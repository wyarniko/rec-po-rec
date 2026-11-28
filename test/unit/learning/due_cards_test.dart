import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/due_cards.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  const hour = Duration(hours: 1);

  group('dueForReview', () {
    test('cards on review due by now, the longest waiting first', () {
      final cards = [
        reviewingCard(production(voda), dueAt: t0.subtract(hour)),
        reviewingCard(production(ruka), dueAt: t0.subtract(hour * 5)),
        reviewingCard(production(ponos), dueAt: t0),
        reviewingCard(production(slovo), dueAt: t0.add(hour)),
        CardProgress(key: production(stolica), state: LearningState.mastered),
        CardProgress(key: production(pisati), state: LearningState.familiar),
      ];

      expect(dueForReview(cards, t0).map((card) => card.key), [
        production(ruka),
        production(voda),
        production(ponos),
      ]);
    });

    test('keeps only the directions of the given mode', () {
      final cards = [
        reviewingCard(production(voda), dueAt: t0),
        reviewingCard(recognition(ruka), dueAt: t0),
      ];

      expect(
        dueForReview(
          cards,
          t0,
          mode: DirectionMode.production,
        ).map((card) => card.key),
        [production(voda)],
      );
      expect(dueForReview(cards, t0, mode: DirectionMode.both), hasLength(2));
    });

    test('a word still learning in another direction waits', () {
      final cards = [
        reviewingCard(production(voda), dueAt: t0),
        CardProgress(key: recognition(voda), state: LearningState.learning),
        reviewingCard(production(ruka), dueAt: t0),
      ];

      expect(dueForReview(cards, t0).map((card) => card.key), [
        production(ruka),
      ]);
    });
  });

  group('nextDueAt', () {
    final cards = [
      reviewingCard(production(voda), dueAt: t0.add(hour * 3)),
      reviewingCard(production(ruka), dueAt: t0.add(hour)),
      reviewingCard(production(ponos), dueAt: t0.subtract(hour)),
      CardProgress(key: production(slovo), state: LearningState.learning),
    ];

    test('the earliest due time of the cards on review', () {
      expect(nextDueAt(cards), t0.subtract(hour));
    });

    test('only times after the given one', () {
      expect(nextDueAt(cards, after: t0), t0.add(hour));
    });

    test('null when nothing is scheduled', () {
      expect(nextDueAt(const []), isNull);
      expect(nextDueAt(cards, after: t0.add(hour * 3)), isNull);
    });
  });
}

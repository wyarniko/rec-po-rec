import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/second_direction.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  const both = AppSettings(learningDirection: DirectionMode.both);

  test('a memorized word gets the other card on review in a day', () {
    final progress = [
      reviewingCard(production(voda), dueAt: t0.add(const Duration(days: 3))),
      CardProgress(key: production(ruka), state: LearningState.mastered),
    ];

    final added = secondDirectionCards(progress, settings: both, now: t0);

    expect(added.map((card) => card.key), [
      recognition(voda),
      recognition(ruka),
    ]);
    for (final card in added) {
      expect(card.state, LearningState.reviewing);
      expect(card.dueAt, t0.add(const Duration(days: 1)));
    }
  });

  test('words not memorized yet and existing cards are left alone', () {
    final progress = [
      CardProgress(key: production(voda), state: LearningState.learning),
      CardProgress(key: production(ruka), state: LearningState.familiar),
      reviewingCard(production(ponos), dueAt: t0),
      CardProgress(key: recognition(ponos), state: LearningState.familiar),
      reviewingCard(production(slovo), dueAt: t0),
      reviewingCard(recognition(slovo), dueAt: t0),
    ];

    expect(secondDirectionCards(progress, settings: both, now: t0), isEmpty);
  });

  test('nothing to add when only one direction is enabled', () {
    final progress = [reviewingCard(production(voda), dueAt: t0)];

    expect(
      secondDirectionCards(progress, settings: const AppSettings(), now: t0),
      isEmpty,
    );
  });

  test('a review direction other than the learning one counts as enabled', () {
    const settings = AppSettings(reviewDirection: DirectionMode.recognition);
    final progress = [reviewingCard(production(voda), dueAt: t0)];

    expect(
      secondDirectionCards(
        progress,
        settings: settings,
        now: t0,
      ).map((card) => card.key),
      [recognition(voda)],
    );
  });
}

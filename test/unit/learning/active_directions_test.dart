import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

void main() {
  group('activeDirections', () {
    test('a single direction', () {
      expect(activeDirections(DirectionMode.recognition, 'voda'), [
        Direction.recognition,
      ]);
      expect(activeDirections(DirectionMode.production, 'voda'), [
        Direction.production,
      ]);
    });

    test('both directions, recognition first', () {
      expect(activeDirections(DirectionMode.both, 'voda'), [
        Direction.recognition,
        Direction.production,
      ]);
    });

    test('one random direction is stable for a word', () {
      final ids = [for (var i = 0; i < 40; i++) 'w$i'];
      final first = {
        for (final id in ids) id: activeDirections(DirectionMode.randomOne, id),
      };
      final again = {
        for (final id in ids) id: activeDirections(DirectionMode.randomOne, id),
      };

      expect(again, first);
      expect(first.values.every((directions) => directions.length == 1), true);
      // Both directions occur across words.
      expect(first.values.map((directions) => directions.single).toSet(), {
        Direction.recognition,
        Direction.production,
      });
    });

    test('the random direction is the same on every run', () {
      // Pinned values: a change of the hash would move words between
      // directions for people who already learn with this setting.
      const expected = {
        'voda': Direction.production,
        'ruka': Direction.recognition,
        'pisati': Direction.production,
        'napisati': Direction.recognition,
      };
      for (final MapEntry(key: id, value: direction) in expected.entries) {
        expect(activeDirections(DirectionMode.randomOne, id), [direction]);
      }
    });
  });

  group('enabledDirections', () {
    test('defaults: production only', () {
      expect(enabledDirections(const AppSettings(), 'voda'), [
        Direction.production,
      ]);
    });

    test('joins learning and review directions in a fixed order', () {
      const settings = AppSettings(reviewDirection: DirectionMode.recognition);

      expect(enabledDirections(settings, 'voda'), [
        Direction.recognition,
        Direction.production,
      ]);
    });
  });
}

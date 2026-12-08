import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';

import '../core/pump_themed.dart';

const _phrase = Word(
  id: 'phrase',
  serbian: 'Ja vrlo malo govorim srpski.',
  translation: 'Я очень мало говорю по-сербски.',
  frequencyRank: 1,
);

const _short = Word(
  id: 'short',
  serbian: 'dan',
  translation: 'день',
  frequencyRank: 2,
);

Future<void> _pumpChoices(WidgetTester tester) => pumpThemed(
  tester,
  ChoiceList(
    options: const [_short, _phrase],
    target: AnswerTarget.serbian,
    script: ScriptMode.both,
    onChosen: (_) {},
  ),
);

void main() {
  group('ChoiceList', () {
    testWidgets('a long phrase wraps by words, not by syllables', (
      tester,
    ) async {
      await _pumpChoices(tester);

      final latin = tester.getSize(find.text('Ja vrlo malo govorim srpski.'));
      final cyrillic = tester.getSize(
        find.text('Ја врло мало говорим српски.'),
      );

      // Latin keeps at least as much room as the Cyrillic beside it.
      expect(latin.width, greaterThanOrEqualTo(cyrillic.width));
      // «govorim» fits on a line: the phrase takes a few lines, not ten.
      expect(latin.height, lessThan(20 * 1.5 * 4));
    });

    testWidgets('an option that wraps is not drawn as an ellipse', (
      tester,
    ) async {
      await _pumpChoices(tester);

      final button = find.ancestor(
        of: find.text('Ja vrlo malo govorim srpski.'),
        matching: find.byType(OutlinedButton),
      );
      final style = tester.widget<OutlinedButton>(button).style!;
      final shape = style.shape!.resolve(const {})! as RoundedRectangleBorder;
      final radius = (shape.borderRadius as BorderRadius).topLeft.x;

      expect(radius, lessThanOrEqualTo(30));
      expect(tester.getSize(button).height, greaterThan(60));
    });
  });
}

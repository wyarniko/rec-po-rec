import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/special_letters_bar.dart';

import 'pump_themed.dart';

void main() {
  group('SpecialLettersBar', () {
    testWidgets('shows the Latin letters and inserts the tapped one', (
      tester,
    ) async {
      final typed = <String>[];
      await pumpThemed(tester, SpecialLettersBar(onLetter: typed.add));

      for (final letter in SpecialLettersBar.latin) {
        expect(find.text(letter), findsOneWidget);
      }
      await tester.tap(find.text('ž'));
      await tester.tap(find.text('š'));

      expect(typed, ['ž', 'š']);
    });

    testWidgets('shows the Cyrillic set when given', (tester) async {
      final typed = <String>[];
      await pumpThemed(
        tester,
        SpecialLettersBar(
          letters: SpecialLettersBar.cyrillic,
          onLetter: typed.add,
        ),
      );

      expect(find.byType(InkWell), findsNWidgets(6));
      await tester.tap(find.text('џ'));
      expect(typed, ['џ']);
    });

    testWidgets('keys are 44 by 44', (tester) async {
      await pumpThemed(tester, SpecialLettersBar(onLetter: (_) {}));

      final key = find.ancestor(
        of: find.text('đ'),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(key), const Size.square(44));
    });
  });
}

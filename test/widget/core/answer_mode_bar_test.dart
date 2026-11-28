import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';

import 'pump_themed.dart';

void main() {
  group('AnswerModeBar', () {
    testWidgets('offers three modes and reports the tapped one', (
      tester,
    ) async {
      final chosen = <AnswerMode>[];
      await pumpThemed(tester, AnswerModeBar(onSelected: chosen.add));

      await tester.tap(find.text('Ввести'));
      await tester.tap(find.text('Показать'));
      await tester.tap(find.text('Варианты'));

      expect(chosen, [
        AnswerMode.typing,
        AnswerMode.reveal,
        AnswerMode.choices,
      ]);
    });

    testWidgets('highlights the selected mode', (tester) async {
      await pumpThemed(
        tester,
        AnswerModeBar(onSelected: (_) {}, selected: AnswerMode.reveal),
      );

      expect(find.widgetWithText(FilledButton, 'Показать'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Ввести'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Варианты'), findsOneWidget);
    });

    testWidgets('buttons are at least 48 tall', (tester) async {
      await pumpThemed(tester, AnswerModeBar(onSelected: (_) {}));

      final button = find.widgetWithText(OutlinedButton, 'Ввести');
      expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
    });
  });
}

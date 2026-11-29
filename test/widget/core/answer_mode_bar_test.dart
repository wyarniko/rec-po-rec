import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

import 'pump_themed.dart';

void main() {
  group('AnswerModeBar', () {
    testWidgets('before a choice offers «Показать ответ» first', (
      tester,
    ) async {
      final chosen = <AnswerMode>[];
      await pumpThemed(tester, AnswerModeBar(onSelected: chosen.add));

      expect(find.text('вспомнили про себя — проверьте'), findsOneWidget);
      await tester.tap(find.text('Показать ответ'));
      await tester.tap(find.text('Написать'));
      await tester.tap(find.text('Выбрать'));

      expect(chosen, [
        AnswerMode.reveal,
        AnswerMode.typing,
        AnswerMode.choices,
      ]);
    });

    testWidgets('once chosen, shows the three ways as segments', (
      tester,
    ) async {
      final chosen = <AnswerMode>[];
      await pumpThemed(
        tester,
        AnswerModeBar(onSelected: chosen.add, selected: AnswerMode.typing),
      );

      final segments = tester.widget<SegmentedButton<AnswerMode>>(
        find.byType(SegmentedButton<AnswerMode>),
      );
      expect(segments.selected, {AnswerMode.typing});
      expect(find.text('Показать ответ'), findsNothing);

      await tester.tap(find.text('Показать'));
      await tester.tap(find.text('Выбрать'));
      expect(chosen, [AnswerMode.reveal, AnswerMode.choices]);
    });

    testWidgets('targets are at least 48 tall', (tester) async {
      await pumpThemed(tester, AnswerModeBar(onSelected: (_) {}));
      expect(
        tester.getSize(find.widgetWithText(OutlinedButton, 'Написать')).height,
        greaterThanOrEqualTo(48),
      );

      await pumpThemed(
        tester,
        AnswerModeBar(onSelected: (_) {}, selected: AnswerMode.choices),
      );
      expect(
        tester.getSize(find.byType(SegmentedButton<AnswerMode>)).height,
        greaterThanOrEqualTo(48),
      );
    });
  });
}

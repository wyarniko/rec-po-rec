import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/session_top_bar.dart';

import 'pump_themed.dart';

const SessionProgress _progress = (
  done: 4,
  total: 16,
  label: 'Повторено 4 из 16',
);

void main() {
  final undo = find.byTooltip('Отменить последнюю оценку');

  group('SessionTopBar', () {
    testWidgets('shows how far the step has gone', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        SessionTopBar(title: 'Занятие', progress: _progress, onClose: () {}),
      );

      expect(find.text('4 / 16'), findsOneWidget);
      expect(find.text('Занятие'), findsNothing);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.25);
      expect(find.bySemanticsLabel('Повторено 4 из 16'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('without a card it shows the title', (tester) async {
      await pumpThemed(
        tester,
        SessionTopBar(title: 'Новые слова', onClose: () {}),
      );

      expect(find.text('Новые слова'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('undo appears only when there is something to undo', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        SessionTopBar(title: '', progress: _progress, onClose: () {}),
      );
      expect(undo, findsNothing);

      final events = <String>[];
      await pumpThemed(
        tester,
        SessionTopBar(
          title: '',
          progress: _progress,
          onClose: () => events.add('close'),
          onUndo: () => events.add('undo'),
        ),
      );
      await tester.tap(find.byTooltip('Закончить занятие'));
      await tester.tap(undo);

      expect(events, ['close', 'undo']);
    });
  });
}

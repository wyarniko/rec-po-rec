import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/session_top_bar.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';

import 'pump_themed.dart';

VoidCallback? _undoAction(WidgetTester tester) => tester
    .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.undo))
    .onPressed;

void main() {
  group('SessionTopBar', () {
    testWidgets('shows the card counters in the tabs', (tester) async {
      await pumpThemed(
        tester,
        SessionTopBar(
          tab: SessionTab.newWords,
          newWordsCount: 3,
          reviewCount: 12,
          onClose: () {},
        ),
      );

      expect(find.text('Новые слова · 3'), findsOneWidget);
      expect(find.text('Повторение · 12'), findsOneWidget);
    });

    testWidgets('undo is disabled when there is nothing to undo', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        SessionTopBar(
          tab: SessionTab.review,
          newWordsCount: 0,
          reviewCount: 1,
          onClose: () {},
        ),
      );

      expect(_undoAction(tester), isNull);
      expect(find.byTooltip('Отменить'), findsOneWidget);
      expect(find.byTooltip('Закрыть'), findsOneWidget);
    });

    testWidgets('reports close, undo and the tapped tab', (tester) async {
      final events = <String>[];
      await pumpThemed(
        tester,
        SessionTopBar(
          tab: SessionTab.newWords,
          newWordsCount: 5,
          reviewCount: 2,
          onClose: () => events.add('close'),
          onUndo: () => events.add('undo'),
          onTabSelected: (tab) => events.add(tab.name),
        ),
      );

      await tester.tap(find.byTooltip('Закрыть'));
      await tester.tap(find.byTooltip('Отменить'));
      await tester.tap(find.text('Повторение · 2'));

      expect(events, ['close', 'undo', 'review']);
    });

    testWidgets('marks the current tab as selected', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        SessionTopBar(
          tab: SessionTab.review,
          newWordsCount: 5,
          reviewCount: 2,
          onClose: () {},
        ),
      );

      expect(
        tester.getSemantics(find.text('Повторение · 2')),
        isSemantics(isSelected: true, isButton: true, label: 'Повторение · 2'),
      );
      expect(
        tester.getSemantics(find.text('Новые слова · 5')),
        isSemantics(
          isSelected: false,
          isButton: true,
          label: 'Новые слова · 5',
        ),
      );
      semantics.dispose();
    });
  });
}

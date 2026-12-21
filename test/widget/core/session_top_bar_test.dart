import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';
import 'package:rec_po_rec/core/widgets/session_top_bar.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';

import 'pump_themed.dart';

VoidCallback? _undoAction(WidgetTester tester) => tester
    .widget<GlassIconButton>(
      find.ancestor(
        of: find.byIcon(Icons.undo),
        matching: find.byType(GlassIconButton),
      ),
    )
    .onPressed;

void main() {
  group('SessionTopBar', () {
    testWidgets('with both parts it shows tabs, the other with its count', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        SessionTopBar(
          title: 'Занятие',
          tab: SessionTab.review,
          newWordsCount: 5,
          reviewCount: 12,
          onClose: () {},
        ),
      );

      expect(find.text('Повторение'), findsOneWidget);
      expect(find.text('Новые · 5'), findsOneWidget);
      expect(find.text('Занятие'), findsNothing);
      expect(
        tester.getCenter(find.text('Повторение')).dx,
        lessThan(tester.getCenter(find.text('Новые · 5')).dx),
      );
    });

    testWidgets('with one part it shows the title instead of tabs', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        SessionTopBar(
          title: 'Новые слова',
          tab: SessionTab.newWords,
          newWordsCount: 3,
          reviewCount: 0,
          onClose: () {},
        ),
      );

      expect(find.text('Новые слова'), findsOneWidget);
      expect(find.text('Повторение · 0'), findsNothing);
      expect(find.text('Повторение'), findsNothing);
    });

    testWidgets('undo is disabled when there is nothing to undo', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        SessionTopBar(
          title: 'Повторение',
          tab: SessionTab.review,
          newWordsCount: 0,
          reviewCount: 1,
          onClose: () {},
        ),
      );

      expect(_undoAction(tester), isNull);
      expect(find.byTooltip('Отменить последнюю оценку'), findsOneWidget);
      expect(find.byTooltip('Закончить занятие'), findsOneWidget);
    });

    testWidgets('reports close, undo and the tapped tab', (tester) async {
      final events = <String>[];
      await pumpThemed(
        tester,
        SessionTopBar(
          title: 'Занятие',
          tab: SessionTab.newWords,
          newWordsCount: 5,
          reviewCount: 2,
          onClose: () => events.add('close'),
          onUndo: () => events.add('undo'),
          onTabSelected: (tab) => events.add(tab.name),
        ),
      );

      await tester.tap(find.byTooltip('Закончить занятие'));
      await tester.tap(find.byTooltip('Отменить последнюю оценку'));
      await tester.tap(find.text('Повторение · 2'));

      expect(events, ['close', 'undo', 'review']);
    });

    testWidgets('marks the current tab as selected', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpThemed(
        tester,
        SessionTopBar(
          title: 'Занятие',
          tab: SessionTab.review,
          newWordsCount: 5,
          reviewCount: 2,
          onClose: () {},
        ),
      );

      expect(
        tester.getSemantics(find.text('Повторение')),
        isSemantics(isSelected: true, isButton: true, label: 'Повторение'),
      );
      expect(
        tester.getSemantics(find.text('Новые · 5')),
        isSemantics(isSelected: false, isButton: true, label: 'Новые · 5'),
      );
      semantics.dispose();
    });
  });
}

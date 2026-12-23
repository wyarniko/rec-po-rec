import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'session_test_support.dart';

void main() {
  group('No new words', () {
    testWidgets('lets the person choose more categories', (tester) async {
      final store = await pumpSession(tester, words: const [ponos]);

      expect(find.text('Новых слов нет'), findsOneWidget);
      await tester.tap(find.text('Выбрать категории'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CheckboxListTile, 'Ложные друзья'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();

      expect(store.settings.selectedCategoryIds, {
        'first-words',
        'false-friends',
      });
      expect(find.text('ponos'), findsOneWidget);
      expect(find.text('0 / 1'), findsOneWidget);
    });
  });

  group('Card menu', () {
    testWidgets('«Пометить ошибку» saves a report with a comment', (
      tester,
    ) async {
      final store = await pumpSession(tester);

      await tester.tap(find.byTooltip('Ещё действия'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Пометить ошибку'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'опечатка',
      );
      await tester.tap(find.text('Пометить'));
      await tester.pumpAndSettle();

      expect(store.errorReports.single.wordId, 'voda');
      expect(store.errorReports.single.comment, 'опечатка');
      expect(find.text('Ошибка помечена'), findsOneWidget);
    });
  });
}

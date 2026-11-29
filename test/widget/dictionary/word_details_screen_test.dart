import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/menu_row.dart';
import 'package:rec_po_rec/features/dictionary/word_details_screen.dart';

import 'dictionary_test_app.dart';

Future<void> _openMenuItem(WidgetTester tester, String item) async {
  await tester.tap(find.byTooltip('Ещё'));
  await tester.pumpAndSettle();
  await _tapButton(tester, item);
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// The texts of the open «⋮» menu.
List<String> _menuItems(WidgetTester tester) => [
  for (final item in tester.widgetList<MenuRow>(find.byType(MenuRow)))
    item.label,
];

void main() {
  group('WordDetailsScreen', () {
    testWidgets('shows the word, its grammar line and the aspect pair', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(
        tester,
        store,
        const WordDetailsScreen(wordId: 'pisati'),
      );

      expect(find.text('pisati'), findsOneWidget);
      expect(find.text('писати'), findsOneWidget);
      expect(find.text('писать'), findsOneWidget);
      expect(find.text('глагол · несов. вид'), findsOneWidget);
      expect(find.text('Новое'), findsOneWidget);
      // The title is the category of the word; the translation is signed.
      expect(find.widgetWithText(AppBar, 'Базовые глаголы'), findsOneWidget);
      expect(find.text('Перевод'), findsOneWidget);

      await tester.tap(find.text('napisati'));
      await tester.pumpAndSettle();

      expect(find.text('написать'), findsOneWidget);
      expect(find.text('глагол · сов. вид'), findsOneWidget);
    });

    testWidgets('shows the marks and when the word comes to review', (
      tester,
    ) async {
      final clock = FixedClock(DateTime(2026, 11, 28, 10));
      final store = await loadStore(clock: clock);
      await store.saveProgress([
        CardProgress(
          key: const CardKey('stolica', Direction.production),
          state: LearningState.reviewing,
          reviewNumber: 3,
          dueAt: DateTime(2026, 11, 29, 10),
        ),
      ]);
      await pumpScreen(
        tester,
        store,
        const WordDetailsScreen(wordId: 'stolica'),
      );

      expect(find.text('Ложный друг'), findsOneWidget);
      expect(find.text('На повторении'), findsOneWidget);
      expect(find.text('Следующее повторение через 1 день'), findsOneWidget);
      // The state is an icon with text, not a chip with a border.
      expect(find.byIcon(Icons.replay), findsOneWidget);
    });

    testWidgets('«Править» and «Пометить ошибку» are buttons in sight', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordDetailsScreen(wordId: 'voda'));

      expect(find.widgetWithText(OutlinedButton, 'Править'), findsOneWidget);
      expect(
        find.widgetWithText(OutlinedButton, 'Пометить ошибку'),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Ещё'));
      await tester.pumpAndSettle();

      expect(_menuItems(tester), ['Скрыть']);
    });

    testWidgets('marks an error with a comment', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordDetailsScreen(wordId: 'voda'));

      await _tapButton(tester, 'Пометить ошибку');
      await tester.enterText(find.byType(TextField), 'неточный перевод');
      await tester.tap(find.text('Пометить'));
      await tester.pumpAndSettle();

      final report = store.errorReports.single;
      expect(report.wordId, 'voda');
      expect(report.comment, 'неточный перевод');
    });

    testWidgets('edits a built-in word and brings back the original', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordDetailsScreen(wordId: 'voda'));

      await _tapButton(tester, 'Править');
      expect(fieldLabeled('Сербское слово'), findsNothing);
      await tester.enterText(fieldLabeled('Перевод'), 'вода, влага');
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();

      expect(store.catalog.wordById('voda')?.translation, 'вода, влага');
      expect(find.text('вода, влага'), findsOneWidget);

      await _openMenuItem(tester, 'Вернуть исходное');

      expect(store.catalog.wordById('voda')?.isEdited, isFalse);
      expect(find.text('вода, влага'), findsNothing);
    });

    testWidgets('hides a built-in word after confirmation', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordDetailsScreen(wordId: 'ruka'));

      await _openMenuItem(tester, 'Скрыть');
      await tester.tap(find.widgetWithText(TextButton, 'Скрыть'));
      await tester.pumpAndSettle();

      expect(store.catalog.wordById('ruka'), isNull);
      expect(find.byType(WordDetailsScreen), findsNothing);
      expect(find.text('Слово скрыто'), findsOneWidget);
    });
  });
}

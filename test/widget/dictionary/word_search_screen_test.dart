import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/dictionary/search_result_tile.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_search_screen.dart';

import 'dictionary_test_app.dart';

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pumpAndSettle();
}

void main() {
  group('WordSearchScreen', () {
    testWidgets('finds a word with diacritics typed without them', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordSearchScreen());

      await _search(tester, 's');

      expect(find.text('š'), findsOneWidget);
      expect(find.byType(SearchResultTile), findsNWidgets(4));
      expect(
        tester.getTopLeft(find.text('š')).dy,
        lessThan(tester.getTopLeft(find.text('stolica')).dy),
      );
    });

    testWidgets('finds a word typed in Cyrillic, with its marks', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordSearchScreen());

      await _search(tester, 'столица');

      expect(find.text('НАЙДЕНО 1 СЛОВО'), findsOneWidget);
      expect(find.text('stolica'), findsOneWidget);
      expect(find.text('стул'), findsOneWidget);
      expect(find.text('Ложный друг'), findsOneWidget);
      expect(find.text('Новое'), findsOneWidget);
    });

    testWidgets('finds a word by its translation and opens its card', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordSearchScreen());

      await _search(tester, 'писать');
      await tester.tap(find.byType(SearchResultTile).first);
      await tester.pumpAndSettle();

      expect(find.text('глагол · несов. вид'), findsOneWidget);
    });

    testWidgets('without a match offers to add an own word', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordSearchScreen());

      await _search(tester, 'abc');

      expect(find.text('НИЧЕГО НЕ НАЙДЕНО'), findsOneWidget);
      expect(find.text('Нет нужного слова?'), findsOneWidget);
      await tester.tap(find.text('Добавить своё слово'));
      await tester.pumpAndSettle();

      expect(find.byType(WordEditorScreen), findsOneWidget);
      final field = tester.widget<TextField>(fieldLabeled('Сербское слово'));
      expect(field.controller?.text, 'abc');
    });
  });
}

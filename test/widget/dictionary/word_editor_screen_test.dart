import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/word_details_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';

import 'dictionary_test_app.dart';

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(fieldLabeled(label), text);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Сохранить'));
  await tester.tap(find.text('Сохранить'));
  await tester.pumpAndSettle();
}

void main() {
  group('WordEditorScreen', () {
    testWidgets('saves an own word to «Свои слова» with its example', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen());

      expect(find.text('Своё слово'), findsOneWidget);
      await _type(tester, 'Сербское слово', 'slovo');
      expect(find.text('Кириллица сама: слово'), findsOneWidget);
      await _type(tester, 'Перевод', 'буква');
      await _type(tester, 'Пример (необязательно)', 'abc');
      await _type(tester, 'Перевод примера', 'абв');
      await _save(tester);

      final word = store.catalog.words.singleWhere((word) => word.isCustom);
      expect(word.serbian, 'slovo');
      expect(word.translation, 'буква');
      expect(word.examples, [const Example(serbian: 'abc', russian: 'абв')]);
      expect(word.categoryIds, [Category.customWordsId]);
      expect(find.byType(WordEditorScreen), findsNothing);
      expect(find.text('Слово добавлено в «Свои слова»'), findsOneWidget);
    });

    testWidgets('keeps a word typed in Cyrillic in Latin script', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen());

      await _type(tester, 'Сербское слово', 'инјекција');
      expect(find.text('Латиница сама: injekcija'), findsOneWidget);
      await _type(tester, 'Сербское слово', 'injekcija');
      expect(find.text('Кириллица сама: инјекција'), findsOneWidget);
    });

    testWidgets('warns that the word is already in the dictionary', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen());

      await _type(tester, 'Сербское слово', 'Stolica');
      expect(find.text('Такое слово уже есть в словаре'), findsOneWidget);
      await _type(tester, 'Сербское слово', 'вода');
      expect(find.text('Такое слово уже есть в словаре'), findsOneWidget);
      await tester.tap(find.text('Открыть'));
      await tester.pumpAndSettle();

      expect(find.byType(WordDetailsScreen), findsOneWidget);
      expect(find.text('сущ. · ж. р.'), findsOneWidget);
    });

    testWidgets('the hint of the Serbian field does not look typed', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen());

      await tester.tap(fieldLabeled('Сербское слово'));
      await tester.pumpAndSettle();

      final hint = tester.widget<Text>(find.text('Латиницей или кириллицей'));
      expect(hint.style?.fontFamily, AppTheme.uiFontFamily);
      expect(hint.style?.fontWeight, FontWeight.w400);
      expect(hint.style?.color, AppTheme.light.colorScheme.onSurfaceVariant);
    });

    testWidgets('does not save without a translation', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const WordEditorScreen());

      await _type(tester, 'Сербское слово', 'slovo');
      await _save(tester);

      expect(find.text('Введите перевод'), findsOneWidget);
      expect(store.catalog.words.where((word) => word.isCustom), isEmpty);
    });

    testWidgets('a new word goes to the category it was added from', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveCustomCategory(
        const Category(
          id: 'own',
          title: 'На работе',
          sortOrder: 10,
          isCustom: true,
        ),
      );
      await pumpScreen(
        tester,
        store,
        const WordEditorScreen(categoryId: 'own'),
      );

      expect(find.text('На работе'), findsOneWidget);
      await _type(tester, 'Сербское слово', 'slovo');
      await _type(tester, 'Перевод', 'буква');
      await _save(tester);

      expect(store.catalog.wordsIn('own').single.serbian, 'slovo');
    });

    testWidgets('edits an own word, its Serbian text included', (tester) async {
      final store = await loadStore();
      await store.saveCustomWord(
        const Word(
          id: 'own-slovo',
          serbian: 'slovo',
          translation: 'буква',
          frequencyRank: 1,
          isCustom: true,
        ),
      );
      final saved = store.catalog.wordById('own-slovo')!;
      await pumpScreen(tester, store, WordEditorScreen(word: saved));

      expect(find.text('Править слово'), findsOneWidget);
      expect(find.text('Такое слово уже есть в словаре'), findsNothing);
      await _type(tester, 'Сербское слово', 'ponos');
      await _type(tester, 'Перевод', 'гордость');
      await _save(tester);

      final edited = store.catalog.wordById('own-slovo');
      expect(edited?.serbian, 'ponos');
      expect(edited?.translation, 'гордость');
      expect(edited?.categoryIds, [Category.customWordsId]);
    });
  });
}

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/import_file.dart';
import 'package:rec_po_rec/features/dictionary/import_screen.dart';

import 'dictionary_test_app.dart';

ImportScreen _screenWith(String content) => ImportScreen(
  pickFile: () async =>
      ImportFile(name: 'words.csv', bytes: utf8.encode(content)),
);

Future<void> _pick(WidgetTester tester) async {
  await tester.tap(find.text('Выбрать файл'));
  await tester.pumpAndSettle();
}

void main() {
  group('ImportScreen', () {
    testWidgets('describes the format before a file is chosen', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, _screenWith(''));

      expect(
        find.text('слово;перевод\nслово;перевод;пример;перевод примера'),
        findsOneWidget,
      );
      expect(find.text('Выбрать файл'), findsOneWidget);
    });

    testWidgets('previews new words, words already there and bad lines', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(
        tester,
        store,
        _screenWith('voda;вода\nslovo;буква;abc;абв\nabc\nponos;\n'),
      );

      await _pick(tester);

      expect(find.text('WORDS.CSV'), findsOneWidget);
      // One new word and one already in the dictionary.
      expect(find.text('1'), findsNWidgets(2));
      expect(find.text('Новых слов'), findsOneWidget);
      expect(find.text('Уже есть в словаре'), findsOneWidget);
      expect(find.text('НЕ ПРОЧИТАНЫ СТРОКИ · 2'), findsOneWidget);
      expect(
        find.text('Строка 3: нужно два или четыре поля через «;»'),
        findsOneWidget,
      );
      expect(find.text('Строка 4: нет перевода'), findsOneWidget);
      expect(find.text('Добавить 1 слово'), findsOneWidget);
    });

    testWidgets('adds the new words to a new category', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, _screenWith('voda;вода\nslovo;буква\n'));
      await _pick(tester);

      expect(fieldLabeled('Название категории'), findsOneWidget);
      await tester.enterText(fieldLabeled('Название категории'), 'Из файла');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Добавить 1 слово'));
      await tester.pumpAndSettle();

      final category = store.catalog.categories.singleWhere((c) => c.isCustom);
      expect(category.title, 'Из файла');
      expect(store.catalog.wordsIn(category.id).single.translation, 'буква');
      expect(find.text('Готово'), findsOneWidget);
      expect(
        find.text('Добавлено 1 слово в категорию «Из файла».'),
        findsOneWidget,
      );
    });

    testWidgets('adds the new words to an existing category', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, _screenWith('slovo;буква\n'));
      await _pick(tester);

      await tester.ensureVisible(find.text('В существующую'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('В существующую'));
      await tester.pumpAndSettle();
      expect(find.text('Свои слова'), findsOneWidget);
      await tester.tap(find.text('Добавить 1 слово'));
      await tester.pumpAndSettle();

      expect(
        store.catalog.wordsIn(Category.customWordsId).single.serbian,
        'slovo',
      );
      expect(store.catalog.categories.where((c) => c.isCustom), isEmpty);
    });

    testWidgets('a file without new words adds nothing', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, _screenWith('voda;вода\n'));
      await _pick(tester);

      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Новых слов нет'),
      );
      expect(button.onPressed, isNull);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/all_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/category_tile.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_screen.dart';
import 'package:rec_po_rec/features/dictionary/import_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';
import 'package:rec_po_rec/features/shell/progress_bar.dart';

import 'dictionary_test_app.dart';

/// The row of the category [title] in the list of all categories.
Finder _row(String title) => find.byWidgetPredicate(
  (widget) => widget is CategoryTile && widget.category.title == title,
);

/// [text] in the row of the category [title].
Finder _inRow(String title, String text) =>
    find.descendant(of: _row(title), matching: find.text(text));

const _allCategories = 'ВСЕ КАТЕГОРИИ · ОТ ПРОСТОГО К СЛОЖНОМУ';

/// Tall enough for the whole tab.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(400, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openAddSheet(WidgetTester tester) async {
  await tester.tap(find.text('Добавить'));
  await tester.pumpAndSettle();
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

Future<void> _tapAndSettle(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  group('DictionaryScreen', () {
    testWidgets('lists categories from simple to hard with word counts', (
      tester,
    ) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('Словарь'), findsOneWidget);
      expect(find.byTooltip('Ещё'), findsOneWidget);
      expect(find.text('Найти слово или перевод'), findsOneWidget);
      expect(find.text(_allCategories), findsOneWidget);
      expect(find.text('Добавить'), findsOneWidget);
      final titles = [
        'Первые слова',
        'Буквы',
        'Еда и магазин',
        'Дом и аренда',
        'Базовые глаголы',
        'Ложные друзья',
      ];
      final tops = [
        for (final title in titles) tester.getTopLeft(_row(title)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(_inRow('Первые слова', '2 слова · новые'), findsOneWidget);
      // The group is a caption over its categories: nothing is folded.
      expect(find.text('Быт'), findsOneWidget);
      // «Свои» comes with the first own word or category.
      expect(find.text('СВОИ'), findsNothing);
      expect(find.text('Свои слова'), findsNothing);
    });

    testWidgets('«Мои слова» counts words by state and opens them', (
      tester,
    ) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await store.saveProgress([
        const CardProgress(
          key: CardKey('voda', Direction.production),
          state: LearningState.learning,
        ),
      ]);
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('Все ${store.catalog.words.length}'), findsOneWidget);
      expect(find.bySemanticsLabel('Повторяю: 0'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Заучиваю: 1'));
      await tester.pumpAndSettle();

      expect(find.byType(AllWordsScreen), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('ruka'), findsNothing);
    });

    testWidgets('«Учу сейчас» lists the chosen categories and leads to '
        '«Что учить»', (tester) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('УЧУ СЕЙЧАС'), findsOneWidget);
      expect(find.text('Первые слова'), findsNWidgets(2));
      expect(find.text('Ложные друзья'), findsOneWidget);
      expect(find.textContaining('осталось 2 новых слова'), findsOneWidget);
      expect(_inRow('Первые слова', 'Учу'), findsOneWidget);
      expect(_inRow('Ложные друзья', 'Учу'), findsNothing);

      await _tapAndSettle(tester, 'Изменить');
      await _tapAndSettle(tester, 'Ложные друзья');
      await _tapAndSettle(tester, 'Готово');

      expect(store.settings.selectedCategoryIds, {
        'first-words',
        'false-friends',
      });
      expect(find.text('Ложные друзья'), findsNWidgets(2));
      expect(_inRow('Ложные друзья', 'Учу'), findsOneWidget);
    });

    testWidgets('a built-in category without words says «скоро»', (
      tester,
    ) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(_inRow('Еда и магазин', 'скоро'), findsOneWidget);
      expect(find.text('скоро'), findsOneWidget);
      expect(_inRow('Дом и аренда', '1 слово · новые'), findsOneWidget);
    });

    testWidgets('the bar of a category shows the share of remembered words', (
      tester,
    ) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await store.saveProgress([
        CardProgress(
          key: const CardKey('voda', Direction.production),
          state: LearningState.reviewing,
          reviewNumber: 1,
          dueAt: DateTime(2030),
        ),
      ]);
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(_inRow('Первые слова', '2 слова · запомнено 1'), findsOneWidget);
      final bar = tester.widget<ProgressBar>(find.byType(ProgressBar));
      expect(bar.value, 0.5);
    });

    testWidgets('«Добавить» leads to an own word, an import or a category', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await _openAddSheet(tester);
      expect(find.text('Добавить в словарь'), findsOneWidget);
      expect(
        find.text('CSV или TXT: «слово;перевод», по строке на слово'),
        findsOneWidget,
      );
      await _tapAndSettle(tester, 'Своё слово');
      expect(find.byType(WordEditorScreen), findsOneWidget);
      await _systemBack(tester);

      await _openAddSheet(tester);
      await _tapAndSettle(tester, 'Импорт из файла');
      expect(find.byType(ImportScreen), findsOneWidget);
      await _systemBack(tester);

      await _openAddSheet(tester);
      await _tapAndSettle(tester, 'Отмена');
      expect(find.text('Добавить в словарь'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('creates an own category with a title and an icon', (
      tester,
    ) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await _openAddSheet(tester);
      await _tapAndSettle(tester, 'Новая категория');
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Работа и документы');
      await tester.pump();
      await tester.tap(find.byTooltip('Звезда'));
      await tester.tap(find.text('Создать'));
      await tester.pumpAndSettle();

      final own = store.catalog.categories.where((c) => c.isCustom).single;
      expect(own.title, 'Работа и документы');
      expect(own.iconName, 'star');
      expect(find.text('СВОИ'), findsOneWidget);
      expect(_row('Работа и документы'), findsOneWidget);
    });

    testWidgets('the menu in the title holds «Пролистать» and the errors', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.tap(find.byTooltip('Ещё'));
      await tester.pumpAndSettle();

      expect(find.text('Пролистать'), findsOneWidget);
      expect(find.text('Помеченные ошибки'), findsOneWidget);
      expect(find.text('Импорт из файла'), findsNothing);
      await _tapAndSettle(tester, 'Пролистать');
      expect(find.widgetWithText(AppBar, 'Пролистать'), findsOneWidget);
    });

    testWidgets('a tap on a category opens its words', (tester) async {
      _useTallScreen(tester);
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.tap(find.text('Базовые глаголы'));
      await tester.pumpAndSettle();

      expect(find.text('pisati'), findsOneWidget);
      expect(find.text('napisati'), findsOneWidget);
    });
  });
}

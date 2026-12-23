import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/category_learn_toggle.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_screen.dart';
import 'package:rec_po_rec/features/dictionary/import_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';

import 'dictionary_test_app.dart';

/// The button that starts or stops learning the category [title].
Finder _toggle(String title) => find.byWidgetPredicate(
  (widget) => widget is CategoryLearnToggle && widget.category.title == title,
);

/// Whether the category [title] is marked as learned.
bool _learned(WidgetTester tester, String title) => tester.any(
  find.descendant(
    of: _toggle(title),
    matching: find.byIcon(Icons.check_circle),
  ),
);

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text)).dy;

Future<void> _openAddSheet(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Добавить'));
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
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('Словарь'), findsOneWidget);
      expect(find.byTooltip('Ещё'), findsOneWidget);
      expect(find.text('Найти слово или перевод'), findsOneWidget);
      expect(find.byTooltip('Добавить'), findsOneWidget);
      final titles = [
        'Учу',
        'Первые слова',
        'Ещё',
        'Буквы',
        'Быт',
        'Базовые глаголы',
        'Ложные друзья',
        'Свои слова',
      ];
      final tops = [for (final title in titles) _top(tester, title)];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(find.text('2 слова'), findsNWidgets(2));
      expect(find.text('0 слов'), findsOneWidget);
    });

    testWidgets('the toggle moves a category to «Учу» and back', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());
      expect(_learned(tester, 'Первые слова'), isTrue);
      expect(_learned(tester, 'Ложные друзья'), isFalse);

      await tester.tap(_toggle('Ложные друзья'));
      await tester.pumpAndSettle();
      await tester.tap(_toggle('Первые слова'));
      await tester.pumpAndSettle();

      expect(store.settings.selectedCategoryIds, {'false-friends'});
      expect(_learned(tester, 'Ложные друзья'), isTrue);
      expect(_learned(tester, 'Первые слова'), isFalse);
      expect(_top(tester, 'Ложные друзья'), lessThan(_top(tester, 'Ещё')));
      expect(_top(tester, 'Первые слова'), greaterThan(_top(tester, 'Ещё')));
      expect(
        tester.getSemantics(_toggle('Ложные друзья')),
        isSemantics(
          label: 'Учить',
          hint: 'Ложные друзья',
          isButton: true,
          isToggled: true,
          hasToggledState: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('a built-in category without words says «скоро»', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.tap(find.text('Быт'));
      await tester.pumpAndSettle();

      expect(find.text('скоро'), findsOneWidget);
      expect(_toggle('Еда и магазин'), findsNothing);
      expect(find.text('1 слово'), findsNWidgets(3));
      expect(_toggle('Дом и аренда'), findsOneWidget);
    });

    testWidgets('a group of categories opens and closes', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('Еда и магазин'), findsNothing);

      await tester.tap(find.text('Быт'));
      await tester.pumpAndSettle();

      expect(find.text('Еда и магазин'), findsOneWidget);
      expect(find.text('Дом и аренда'), findsOneWidget);

      await tester.tap(find.text('Быт'));
      await tester.pumpAndSettle();
      expect(find.text('Еда и магазин'), findsNothing);
    });

    testWidgets('the bar of a category shows the share of remembered words', (
      tester,
    ) async {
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

      expect(find.text('1 из 2'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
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
      expect(find.text('Работа и документы'), findsOneWidget);
      expect(_toggle('Работа и документы'), findsOneWidget);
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

    testWidgets('the category menu resets progress after confirmation', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveProgress([
        const CardProgress(
          key: CardKey('voda', Direction.production),
          state: LearningState.familiar,
        ),
      ]);
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.longPress(find.text('Первые слова'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Сбросить прогресс'));
      await tester.pumpAndSettle();
      expect(find.text('Сбросить прогресс?'), findsOneWidget);
      await tester.tap(find.text('Сбросить'));
      await tester.pumpAndSettle();

      expect(store.stateOf('voda'), LearningState.newWord);
    });

    testWidgets('a tap on a category opens its words', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.tap(find.text('Базовые глаголы'));
      await tester.pumpAndSettle();

      expect(find.text('pisati'), findsOneWidget);
      expect(find.text('napisati'), findsOneWidget);
    });
  });
}

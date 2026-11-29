import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_screen.dart';

import 'dictionary_test_app.dart';

Finder _learnBox(String title) => find.byWidgetPredicate(
  (widget) => widget is Checkbox && widget.semanticLabel == 'Учить: $title',
);

void main() {
  group('DictionaryScreen', () {
    testWidgets('lists categories from simple to hard with word counts', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('КАТЕГОРИИ · ОТ ПРОСТОГО К СЛОЖНОМУ'), findsOneWidget);
      expect(find.text('Слово или перевод'), findsOneWidget);
      expect(find.text('Добавить слово'), findsOneWidget);
      final titles = [
        'Первые слова',
        'Буквы',
        'Быт',
        'Базовые глаголы',
        'Ложные друзья',
        'Свои слова',
      ];
      final tops = [
        for (final title in titles) tester.getTopLeft(find.text(title)).dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(find.text('2 слова'), findsNWidgets(2));
      expect(find.text('0 слов'), findsOneWidget);
    });

    testWidgets('«учить» chooses a category for study and back', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.tap(_learnBox('Ложные друзья'));
      await tester.pumpAndSettle();
      await tester.tap(_learnBox('Первые слова'));
      await tester.pumpAndSettle();

      expect(store.settings.selectedCategoryIds, {'false-friends'});
      expect(tester.widget<Checkbox>(_learnBox('Ложные друзья')).value, isTrue);
      expect(tester.widget<Checkbox>(_learnBox('Первые слова')).value, isFalse);
    });

    testWidgets('a group of categories opens and closes', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      expect(find.text('Еда и магазин, Дом и аренда · 1 слово'), findsOne);
      expect(find.text('Еда и магазин'), findsNothing);

      await tester.tap(find.text('Быт'));
      await tester.pumpAndSettle();

      expect(find.text('2 категории · 1 слово'), findsOneWidget);
      expect(find.text('Еда и магазин'), findsOneWidget);
      expect(find.text('Дом и аренда'), findsOneWidget);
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

      final bars = tester.widgetList<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bars.map((bar) => bar.value), contains(0.5));
    });

    testWidgets('creates an own category with a title and an icon', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const DictionaryScreen());

      await tester.ensureVisible(find.text('Новая категория'));
      await tester.tap(find.text('Новая категория'));
      await tester.pumpAndSettle();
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

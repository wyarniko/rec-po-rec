import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/category_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_list_tile.dart';

import 'dictionary_test_app.dart';

Finder _inTileOf(String serbian, Finder finder) => find.descendant(
  of: find.ancestor(
    of: find.text(serbian),
    matching: find.byType(WordListTile),
  ),
  matching: finder,
);

void main() {
  group('CategoryWordsScreen', () {
    testWidgets('lists the words of a category with their states', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveProgress([
        const CardProgress(
          key: CardKey('voda', Direction.production),
          state: LearningState.familiar,
        ),
      ]);
      await pumpScreen(
        tester,
        store,
        const CategoryWordsScreen(categoryId: 'first-words'),
      );

      expect(find.text('Первые слова'), findsOneWidget);
      expect(find.text('2 СЛОВА · ЗАПОМНЕНО 0'), findsOneWidget);
      expect(_inTileOf('voda', find.text('Знакомое')), findsOneWidget);
      expect(_inTileOf('ruka', find.text('Новое')), findsOneWidget);
      // Each state has its icon: a check for a familiar word, an empty
      // circle for a new one.
      expect(_inTileOf('voda', find.byIcon(Icons.check)), findsOneWidget);
      expect(
        _inTileOf('ruka', find.byIcon(Icons.circle_outlined)),
        findsOneWidget,
      );
      // The Cyrillic spelling and the translation.
      expect(_inTileOf('voda', find.text('вода')), findsNWidgets(2));
    });

    testWidgets('«Начать учить» sends a familiar word to learning', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveProgress([
        const CardProgress(
          key: CardKey('voda', Direction.production),
          state: LearningState.familiar,
        ),
      ]);
      await pumpScreen(
        tester,
        store,
        const CategoryWordsScreen(categoryId: 'first-words'),
      );

      await tester.tap(_inTileOf('voda', find.text('Начать учить')));
      await tester.pumpAndSettle();

      expect(store.stateOf('voda'), LearningState.learning);
      expect(_inTileOf('voda', find.text('Заучивается')), findsOneWidget);
      expect(_inTileOf('voda', find.byIcon(Icons.contrast)), findsOneWidget);
      expect(_inTileOf('voda', find.text('Начать учить')), findsNothing);
    });

    testWidgets('an own category can be renamed and deleted from its menu', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveCustomCategory(
        const Category(
          id: 'own',
          title: 'Мои слова',
          sortOrder: 10,
          isCustom: true,
        ),
      );
      await pumpScreen(
        tester,
        store,
        const CategoryWordsScreen(categoryId: 'own'),
      );
      expect(find.text('В категории пока нет слов'), findsOneWidget);

      await tester.tap(find.byTooltip('Действия с категорией'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Переименовать'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'На работе');
      await tester.pump();
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
      expect(store.catalog.categoryById('own')?.title, 'На работе');
      expect(find.text('На работе'), findsOneWidget);

      await tester.tap(find.byTooltip('Действия с категорией'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Удалить'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Удалить'));
      await tester.pumpAndSettle();

      expect(store.catalog.categoryById('own'), isNull);
      expect(find.byType(CategoryWordsScreen), findsNothing);
    });

    testWidgets('a built-in category offers only «Сбросить прогресс»', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(
        tester,
        store,
        const CategoryWordsScreen(categoryId: 'first-words'),
      );

      await tester.tap(find.byTooltip('Действия с категорией'));
      await tester.pumpAndSettle();

      expect(find.text('Сбросить прогресс'), findsOneWidget);
      expect(find.text('Переименовать'), findsNothing);
      expect(find.text('Удалить'), findsNothing);
    });
  });
}

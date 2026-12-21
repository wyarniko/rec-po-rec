import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_setup_screen.dart';
import 'package:rec_po_rec/features/dictionary/all_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_details_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_list_tile.dart';

import 'dictionary_test_app.dart';

final _now = DateTime(2026, 11, 28, 10);

Finder _tile(String wordId) => find.byWidgetPredicate(
  (widget) => widget is WordListTile && widget.word.id == wordId,
);

/// Ids of the words in view, from top to bottom.
List<String> _shown(WidgetTester tester) => [
  for (final tile in tester.widgetList<WordListTile>(find.byType(WordListTile)))
    tile.word.id,
];

CardProgress _reviewing(String wordId, Duration left) => CardProgress(
  key: CardKey(wordId, Direction.production),
  state: LearningState.reviewing,
  reviewNumber: 1,
  dueAt: _now.add(left),
);

Future<AppStore> _pumpAll(
  WidgetTester tester, {
  List<CardProgress> progress = const [],
  LearningState? state,
}) async {
  tester.view.physicalSize = const Size(400, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = await loadStore(clock: FixedClock(_now));
  await store.saveProgress(progress);
  await pumpScreen(tester, store, AllWordsScreen(state: state));

  return store;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Filter and order', () {
    testWidgets('the filter shows only words in the chosen state', (
      tester,
    ) async {
      final store = await _pumpAll(
        tester,
        progress: [_reviewing('voda', Duration.zero)],
      );
      final total = store.catalog.words.length;
      expect(find.text('Все $total'), findsOneWidget);
      expect(find.text('Новые ${total - 1}'), findsOneWidget);
      // States without words are not offered.
      expect(find.textContaining('Освоенные'), findsNothing);

      await _tap(tester, find.text('На повторении 1'));

      expect(_shown(tester), ['voda']);
    });

    testWidgets('words on review come by day, the nearest first', (
      tester,
    ) async {
      await _pumpAll(
        tester,
        state: LearningState.reviewing,
        progress: [
          _reviewing('voda', const Duration(days: 30)),
          _reviewing('ruka', const Duration(days: 1)),
          _reviewing('pisati', const Duration(days: 4)),
          _reviewing('stolica', const Duration(hours: -3)),
        ],
      );

      expect(_shown(tester), ['stolica', 'ruka', 'pisati', 'voda']);
      for (final day in ['Сегодня', 'Завтра', 'В ближайшие 7 дней', 'Позже']) {
        expect(find.text('$day · 1'), findsOneWidget, reason: day);
      }
    });

    testWidgets('the alphabet puts «š» after «s», as in Serbian', (
      tester,
    ) async {
      await _pumpAll(tester);

      await _tap(tester, find.byTooltip('Порядок слов'));
      expect(find.text('Сначала ближайшие'), findsNothing);
      await _tap(tester, find.text('По алфавиту'));

      final order = _shown(tester);
      expect(order.indexOf('stolica'), lessThan(order.indexOf('voda')));
      final letter = tester
          .widgetList<WordListTile>(find.byType(WordListTile))
          .singleWhere((tile) => tile.word.serbian == 'š')
          .word
          .id;
      expect(order.indexOf(letter), greaterThan(order.indexOf('stolica')));
    });

    testWidgets('«Пролистать» takes the filter and every category', (
      tester,
    ) async {
      final store = await _pumpAll(
        tester,
        progress: [_reviewing('stolica', Duration.zero)],
        state: LearningState.reviewing,
      );
      await _tap(tester, find.byTooltip('Пролистать'));

      final setup = tester.widget<BrowseSetupScreen>(
        find.byType(BrowseSetupScreen),
      );
      expect(setup.states, {LearningState.reviewing});
      expect(setup.categoryIds, hasLength(store.catalog.categories.length));
      expect(find.text('Листать · 1 слово'), findsOneWidget);
    });
  });

  group('Picking words', () {
    testWidgets('a tap opens the card, a long press starts picking', (
      tester,
    ) async {
      await _pumpAll(tester);

      await tester.longPress(_tile('voda'));
      await tester.pumpAndSettle();
      expect(find.text('Выбрано 1'), findsOneWidget);
      await _tap(tester, _tile('ruka'));
      expect(find.text('Выбрано 2'), findsOneWidget);
      await _tap(tester, _tile('voda'));
      expect(find.text('Выбрано 1'), findsOneWidget);

      // «Назад» of the system ends picking, not the screen.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Все слова'), findsOneWidget);
      await _tap(tester, _tile('ruka'));
      expect(find.byType(WordDetailsScreen), findsOneWidget);
    });

    testWidgets('«Начать учить» moves the picked words and can be undone', (
      tester,
    ) async {
      final store = await _pumpAll(
        tester,
        progress: [_reviewing('stolica', Duration.zero)],
      );
      await _tap(tester, find.text('Выбрать'));
      for (final id in ['voda', 'ruka', 'stolica']) {
        await _tap(tester, _tile(id));
      }

      await _tap(tester, find.text('Начать учить'));

      expect(store.stateOf('voda'), LearningState.learning);
      expect(store.stateOf('ruka'), LearningState.learning);
      // A word on review is not started over.
      expect(store.stateOf('stolica'), LearningState.reviewing);
      expect(find.text('Все слова'), findsOneWidget);
      expect(find.text('Начали учить 2 слова'), findsOneWidget);

      await _tap(tester, find.text('Отменить'));

      expect(store.stateOf('voda'), LearningState.newWord);
      expect(store.stateOf('ruka'), LearningState.newWord);
      expect(store.stateOf('stolica'), LearningState.reviewing);
    });

    testWidgets('«Уже знаю» works for new words only', (tester) async {
      final store = await _pumpAll(
        tester,
        progress: [_reviewing('voda', Duration.zero)],
      );
      FilledButton known() =>
          tester.widget(find.widgetWithText(FilledButton, 'Уже знаю'));

      await tester.longPress(_tile('voda'));
      await tester.pumpAndSettle();
      expect(known().onPressed, isNull);

      await _tap(tester, _tile('ruka'));
      await _tap(tester, find.text('Уже знаю'));

      expect(store.stateOf('ruka'), LearningState.familiar);
      expect(store.stateOf('voda'), LearningState.reviewing);
    });

    testWidgets('«Выбрать все» picks what the filter shows', (tester) async {
      final store = await _pumpAll(
        tester,
        progress: [_reviewing('voda', Duration.zero)],
        state: LearningState.newWord,
      );
      final fresh = store.catalog.words.length - 1;

      await _tap(tester, find.text('Выбрать'));
      expect(find.text('Выберите слова'), findsOneWidget);
      await _tap(tester, find.text('Выбрать все'));
      expect(find.text('Выбрано $fresh'), findsOneWidget);

      await _tap(tester, find.text('Снять выбор'));
      expect(find.text('Выберите слова'), findsOneWidget);
    });

    testWidgets('picked words go to an own category', (tester) async {
      final store = await loadStore();
      await store.saveCustomCategory(
        const Category(
          id: 'own',
          title: 'На работе',
          sortOrder: 10,
          isCustom: true,
        ),
      );
      await pumpScreen(tester, store, const AllWordsScreen());
      await tester.longPress(_tile('voda'));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip('Ещё'));
      await _tap(tester, find.text('Добавить в категорию'));
      await _tap(tester, find.text('На работе'));

      expect(store.catalog.wordsIn('own').single.id, 'voda');
      expect(find.text('Добавлено в «На работе»: 1 слово'), findsOneWidget);
    });

    testWidgets('hiding asks first and can be undone', (tester) async {
      final store = await _pumpAll(tester);
      await tester.longPress(_tile('voda'));
      await tester.pumpAndSettle();

      await _tap(tester, find.byTooltip('Ещё'));
      await _tap(tester, find.text('Скрыть из словаря'));
      expect(find.text('Скрыть 1 слово?'), findsOneWidget);
      await _tap(tester, find.text('Скрыть'));

      expect(store.catalog.wordById('voda'), isNull);
      expect(_tile('voda'), findsNothing);

      await _tap(tester, find.text('Отменить'));
      expect(store.catalog.wordById('voda'), isNotNull);
    });
  });
}

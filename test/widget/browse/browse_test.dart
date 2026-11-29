import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_card.dart';
import 'package:rec_po_rec/features/browse/browse_setup_screen.dart';

import '../dictionary/dictionary_test_app.dart';

void main() {
  group('BrowseSetupScreen', () {
    testWidgets('counts the words of the chosen categories and states', (
      tester,
    ) async {
      final store = await loadStore();
      await store.saveProgress([
        const CardProgress(
          key: CardKey('voda', Direction.production),
          state: LearningState.familiar,
        ),
      ]);
      await pumpScreen(tester, store, const BrowseSetupScreen());

      expect(
        find.text(
          'Просмотр карточек без оценки. На прогресс, статистику и серию не '
          'влияет.',
        ),
        findsOneWidget,
      );
      expect(find.text('Листать · 2 слова'), findsOneWidget);
      expect(find.text('Выбрано: 1 категория'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Знакомое'));
      await tester.pumpAndSettle();
      expect(find.text('Листать · 1 слово'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilterChip, 'Новое'));
      await tester.pumpAndSettle();
      expect(
        find.text('Под условия не подходит ни одно слово'),
        findsOneWidget,
      );
    });

    testWidgets('takes other categories from the picker', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const BrowseSetupScreen());

      await tester.ensureVisible(find.text('Выбрано: 1 категория'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Выбрано: 1 категория'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(CheckboxListTile, 'Базовые глаголы'),
      );
      await tester.tap(find.text('Готово'));
      await tester.pumpAndSettle();

      expect(find.text('Выбрано: 2 категории'), findsOneWidget);
      expect(find.text('Листать · 4 слова'), findsOneWidget);
    });
  });

  group('BrowseScreen', () {
    testWidgets('shows the cards one by one and opens them on a tap', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const BrowseSetupScreen());

      await tester.tap(find.text('Листать · 2 слова'));
      await tester.pumpAndSettle();

      expect(find.text('1 из 2'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('Нажмите, чтобы открыть ответ'), findsOneWidget);

      await tester.tap(find.byType(BrowseCard));
      await tester.pumpAndSettle();
      expect(find.text('Нажмите, чтобы открыть ответ'), findsNothing);
      // The Cyrillic spelling and the translation.
      expect(find.text('вода'), findsNWidgets(2));

      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('2 из 2'), findsOneWidget);
      expect(find.text('ruka'), findsOneWidget);
    });

    testWidgets('can start from the Russian side, open at once', (
      tester,
    ) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const BrowseSetupScreen());

      await tester.tap(find.text('Русская'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Раскрывать перевод сразу'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Листать · 2 слова'));
      await tester.pumpAndSettle();

      expect(find.text('Нажмите, чтобы открыть ответ'), findsNothing);
      expect(find.text('voda'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('вода').first).dy,
        lessThan(tester.getTopLeft(find.text('voda')).dy),
      );
    });

    testWidgets('changes no progress, log or statistics', (tester) async {
      final store = await loadStore();
      await pumpScreen(tester, store, const BrowseSetupScreen());

      await tester.tap(find.text('Листать · 2 слова'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BrowseCard));
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BrowseCard));
      await tester.pumpAndSettle();

      expect(store.progress, isEmpty);
      expect(store.log, isEmpty);
      expect(await store.services.progress.allProgress(), isEmpty);
      expect(await store.services.progress.logSince(DateTime(2000)), isEmpty);
      expect(store.stateOf('voda'), LearningState.newWord);
    });
  });
}

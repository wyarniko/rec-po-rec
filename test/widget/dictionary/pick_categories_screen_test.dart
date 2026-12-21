import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/dictionary/category_check_tile.dart';
import 'package:rec_po_rec/features/dictionary/pick_categories_screen.dart';

import 'dictionary_test_app.dart';

CheckboxListTile _box(WidgetTester tester, String title) =>
    tester.widget(find.widgetWithText(CheckboxListTile, title));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows what is chosen and how long the new words last', (
    tester,
  ) async {
    final store = await loadStore();
    await pumpScreen(tester, store, const PickCategoriesScreen());

    expect(_box(tester, 'Первые слова').value, isTrue);
    expect(_box(tester, 'Буквы').value, isFalse);
    expect(find.text('1 категория · 2 новых слова, на 1 день'), findsOne);
    // The next one from simple to hard is marked.
    final next = tester.widget<CategoryCheckTile>(
      find.widgetWithText(CategoryCheckTile, 'Буквы'),
    );
    expect(next.isNext, isTrue);

    await _tap(tester, find.text('Первые слова'));
    expect(find.text('Без категорий новые слова не приходят'), findsOneWidget);
  });

  testWidgets('«Готово» saves the choice', (tester) async {
    final store = await loadStore();
    await pumpScreen(tester, store, const PickCategoriesScreen());

    await _tap(tester, find.text('Буквы'));
    expect(store.settings.selectedCategoryIds, {'first-words'});
    await _tap(tester, find.text('Готово'));

    expect(store.settings.selectedCategoryIds, {'first-words', 'letters'});
    expect(find.byType(PickCategoriesScreen), findsNothing);
  });

  testWidgets('«✕» leaves the choice as it was', (tester) async {
    final store = await loadStore();
    await pumpScreen(tester, store, const PickCategoriesScreen());

    await _tap(tester, find.text('Буквы'));
    await tester.tap(find.byTooltip('Закрыть'));
    await tester.pumpAndSettle();

    expect(store.settings.selectedCategoryIds, {'first-words'});
    expect(find.byType(PickCategoriesScreen), findsNothing);
  });

  testWidgets('a built-in category without words cannot be ticked', (
    tester,
  ) async {
    await pumpScreen(tester, await loadStore(), const PickCategoriesScreen());

    await tester.ensureVisible(find.text('Еда и магазин'));
    expect(_box(tester, 'Еда и магазин').onChanged, isNull);
    expect(find.text('скоро'), findsOneWidget);
  });
}

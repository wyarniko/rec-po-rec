import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/stats/practice_strip.dart';
import 'package:rec_po_rec/features/stats/stats_screen.dart';
import 'package:rec_po_rec/features/stats/word_forecast.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

import '../shell/shell_test_support.dart';

/// The legend row of [label] shows [count].
void _expectLegend(String label, int count) {
  final row = find.ancestor(of: find.text(label), matching: find.byType(Row));
  expect(
    find.descendant(of: row.first, matching: find.text('$count')),
    findsOneWidget,
    reason: label,
  );
}

void main() {
  testWidgets('counts words by state', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = await testStore(
      progress: [
        card('voda', LearningState.learning),
        card(
          'ruka',
          LearningState.reviewing,
          dueAt: testNow.add(const Duration(days: 1)),
        ),
        card('slovo', LearningState.familiar),
        card('ponos', LearningState.mastered),
      ],
    );
    await pumpScreen(tester, store, const StatsScreen());

    expect(find.text('всего 6'), findsOneWidget);
    _expectLegend('Новое', 2);
    _expectLegend('Знакомое', 1);
    _expectLegend('Заучивается', 1);
    _expectLegend('На повторении', 1);
    _expectLegend('Освоено', 1);
    expect(
      find.bySemanticsLabel(
        'Новое 2, Знакомое 1, Заучивается 1, На повторении 1, Освоено 1',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('word state counts skip hidden words', () async {
    final store = await testStore(
      progress: [card('voda', LearningState.familiar)],
    );
    await store.services.userContent.setHidden('ruka', hidden: true);
    await store.reloadCatalog();

    final counts = WordStateCounts.fromStore(store);

    expect(counts.total, 5);
    expect(counts[LearningState.familiar], 1);
    expect(counts[LearningState.newWord], 4);
  });

  testWidgets('shows the streak and two weeks from Monday', (tester) async {
    final semantics = tester.ensureSemantics();
    final yesterday = testNow.subtract(const Duration(days: 1));
    final store = await testStore(
      log: [
        answer('voda', yesterday),
        answer('voda', testNow),
        // Selection does not count toward the streak.
        answer(
          'ruka',
          testNow.subtract(const Duration(days: 3)),
          phase: LearningPhase.selection,
        ),
      ],
    );
    await pumpScreen(tester, store, const StatsScreen());

    expect(find.text('2 дня подряд', findRichText: true), findsOneWidget);
    expect(find.text('Рекорд'), findsOneWidget);
    expect(
      find.text('Сегодня засчитан. Отбор и «Пролистать» в серию не идут.'),
      findsOneWidget,
    );
    // Saturday 28 November: the weeks run from Monday 16 to Sunday 29.
    for (final label in [
      'Сегодня, 28 ноября, были занятия',
      '27 ноября, были занятия',
      '25 ноября, занятий не было',
      '16 ноября, занятий не было',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel(RegExp('15 ноября')), findsNothing);
    // Sunday is still ahead: blank, not «no practice».
    expect(find.bySemanticsLabel(RegExp('29 ноября')), findsNothing);
    Finder inStrip(String text) => find.descendant(
      of: find.byType(PracticeStrip),
      matching: find.text(text),
    );
    expect(inStrip('29'), findsOneWidget);
    expect(
      tester.getCenter(inStrip('16')).dx,
      tester.getCenter(inStrip('Пн')).dx,
    );
    expect(
      tester.getCenter(inStrip('29')).dx,
      tester.getCenter(inStrip('Вс')).dx,
    );
    semantics.dispose();
  });

  test('the calendar starts on the Monday a week before this one', () {
    final dates = PracticeStrip.datesAround(testNow);

    expect(dates, hasLength(14));
    expect(dates.first, DateTime(2026, 11, 16));
    expect(dates.last, DateTime(2026, 11, 29));
    expect(
      PracticeStrip.datesAround(DateTime(2026, 11, 16, 8)).first,
      DateTime(2026, 11, 9),
    );
    expect(
      PracticeStrip.datesAround(DateTime(2026, 11, 22, 23)).last,
      DateTime(2026, 11, 22),
    );
  });

  testWidgets('says when today does not count yet', (tester) async {
    await pumpScreen(tester, await testStore(), const StatsScreen());

    expect(find.textContaining('Сегодня ещё не засчитан'), findsOneWidget);
  });

  testWidgets('forecasts review words for a week, overdue ones today', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final store = await testStore(
      progress: [
        card(
          'voda',
          LearningState.reviewing,
          dueAt: testNow.subtract(const Duration(days: 1)),
        ),
        card(
          'ruka',
          LearningState.reviewing,
          dueAt: testNow.add(const Duration(days: 1)),
        ),
        card(
          'dobar-dan',
          LearningState.reviewing,
          dueAt: testNow.add(const Duration(days: 10)),
        ),
      ],
    );
    await pumpScreen(tester, store, const StatsScreen());
    await tester.scrollUntilVisible(find.text('Повторения на неделю'), 200);

    expect(find.text('2 слова'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Сегодня 1, Вс 1, Пн 0, Вт 0, Ср 0, Чт 0, Пт 0'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('a word due in both directions counts once in the forecast', () {
    final forecast = wordForecast([
      for (final direction in Direction.values)
        CardProgress(
          key: CardKey('voda', direction),
          state: LearningState.reviewing,
          dueAt: testNow,
        ),
      card('ruka', LearningState.reviewing, dueAt: testNow),
    ], now: testNow);

    expect(forecast.today, 2);
    expect(forecast.total, 2);
  });

  testWidgets('the legend shows each state with its icon', (tester) async {
    await pumpScreen(tester, await testStore(), const StatsScreen());

    for (final (label, icon) in [
      ('Новое', Icons.circle_outlined),
      ('Знакомое', Icons.check),
      ('Заучивается', Icons.contrast),
      ('На повторении', Icons.replay),
      ('Освоено', Icons.star_outline),
    ]) {
      final row = find.ancestor(
        of: find.text(label),
        matching: find.byType(Row),
      );
      expect(
        find.descendant(of: row.first, matching: find.byIcon(icon)),
        findsOneWidget,
        reason: label,
      );
    }
  });

  testWidgets('shows the daily goal', (tester) async {
    final store = await testStore(
      log: [
        answer('voda', testNow, memorized: true),
        answer('ruka', testNow, memorized: true),
      ],
    );
    await pumpScreen(tester, store, const StatsScreen());
    await tester.scrollUntilVisible(find.text('Цель дня'), 200);

    expect(
      find.text('2 из 10 новых слов запомнено', findRichText: true),
      findsOneWidget,
    );
  });
}

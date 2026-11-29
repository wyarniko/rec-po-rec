import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';

import '../shell/shell_test_support.dart';

/// A store where voda is due, ruka comes back in three hours, one word was
/// memorized today and the last three days had practice.
Future<AppStore> _busyStore() {
  final today = testNow.subtract(const Duration(hours: 1));

  return testStore(
    progress: [
      card('voda', LearningState.reviewing, dueAt: today),
      card(
        'ruka',
        LearningState.reviewing,
        dueAt: testNow.add(const Duration(hours: 3)),
      ),
      // Not in the selected categories: it does not come to review.
      card('slovo', LearningState.reviewing, dueAt: today),
    ],
    log: [
      answer('voda', today.subtract(const Duration(days: 2))),
      answer('voda', today.subtract(const Duration(days: 1))),
      answer('ruka', today, memorized: true),
    ],
  );
}

Finder _rich(String text) => find.text(text, findRichText: true);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the daily goal', (tester) async {
    await pumpScreen(tester, await _busyStore(), const HomeScreen());

    expect(find.text('ЦЕЛЬ ДНЯ'), findsOneWidget);
    expect(find.text('осталось 9 слов'), findsOneWidget);
    expect(_rich('1  из 10  новых слов запомнено'), findsOneWidget);
  });

  testWidgets('shows the streak and the review waiting', (tester) async {
    await pumpScreen(tester, await _busyStore(), const HomeScreen());

    expect(_rich('3 дня'), findsOneWidget);
    expect(find.text('Рекорд — 3 дня'), findsOneWidget);
    expect(_rich('1 слово ждёт'), findsOneWidget);
    expect(find.text('Ещё 1 — через 3 часа'), findsOneWidget);
  });

  testWidgets('a fresh start has no streak and nothing to review', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HomeScreen());

    expect(find.text('Начните сегодня'), findsOneWidget);
    expect(find.text('Следующих пока нет'), findsOneWidget);
    expect(find.text('Повторять нечего — сразу 3 новых'), findsOneWidget);
    expect(find.text('Повторение'), findsOneWidget);
  });

  testWidgets('session buttons name what comes', (tester) async {
    await pumpScreen(tester, await _busyStore(), const HomeScreen());

    expect(find.text('Смешанный режим'), findsOneWidget);
    expect(find.text('Сначала 1 на повторение, затем 1 новое'), findsOneWidget);
    expect(find.text('Новые слова'), findsOneWidget);
    expect(find.text('Повторение · 1'), findsOneWidget);
  });

  testWidgets('each session button opens the session in its mode', (
    tester,
  ) async {
    await pumpScreen(tester, await _busyStore(), const HomeScreen());

    for (final (label, mode) in [
      ('Смешанный режим', SessionMode.mixed),
      ('Новые слова', SessionMode.newWords),
      ('Повторение · 1', SessionMode.review),
    ]) {
      await _tapVisible(tester, find.text(label));
      final screen = tester.widget<SessionScreen>(find.byType(SessionScreen));
      expect(screen.mode, mode);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('lists the selected categories and their new words', (
    tester,
  ) async {
    var changed = 0;
    await pumpScreen(
      tester,
      await _busyStore(),
      HomeScreen(onChangeCategories: () => changed += 1),
    );

    expect(find.text('УЧУ ИЗ КАТЕГОРИЙ · 2'), findsOneWidget);
    expect(find.text('Первые слова'), findsOneWidget);
    expect(find.text('Приветствия и вежливость'), findsOneWidget);
    expect(find.text('Новых слов в них осталось: 1 из 3'), findsOneWidget);

    await _tapVisible(tester, find.text('Изменить'));
    expect(changed, 1);
  });

  testWidgets('«Как читать» and «Пролистать» open their screens', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HomeScreen());

    await _tapVisible(tester, find.byTooltip('Как читать: буквы и звуки'));
    expect(find.byType(HowToReadScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Пролистать'));
    expect(find.widgetWithText(AppBar, 'Пролистать'), findsOneWidget);
  });
}

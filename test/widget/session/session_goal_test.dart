import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

import 'session_test_support.dart';

void main() {
  Future<void> memorizeShown(WidgetTester tester) async {
    await showAnswer(tester);
    await swipe(tester, SwipeSide.left);
  }

  group('Daily goal', () {
    testWidgets('reaching the goal shows «Цель дня выполнена»', (tester) async {
      final store = await pumpSession(
        tester,
        settings: latinSettings.copyWith(dailyGoal: 1),
        progress: [learning(voda), learning(ruka)],
      );

      await memorizeShown(tester);

      expect(find.text('Цель дня выполнена'), findsOneWidget);
      expect(find.text('Серия продлена: 1 день'), findsOneWidget);
      expect(find.text('Рекорд — 1 день'), findsOneWidget);
      expect(find.text('Завтра — 1 повторение'), findsOneWidget);

      // «Готово на сегодня» is the main action, «Ещё 5» the second one.
      expect(
        find.widgetWithText(FilledButton, 'Готово на сегодня'),
        findsOneWidget,
      );
      await tester.tap(find.text('Ещё 5 новых слов'));
      await tester.pumpAndSettle();

      expect(store.dailyProgress().target, 6);
      expect(find.text('рука'), findsOneWidget);
    });

    testWidgets('a goal reached earlier today is not shown again', (
      tester,
    ) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(dailyGoal: 1),
        log: memorizedToday(4),
        progress: [learning(voda), learning(ruka)],
      );
      await memorizeShown(tester);
      expect(find.text('Цель дня выполнена'), findsNothing);
    });

    testWidgets('«Готово на сегодня» closes the session', (tester) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(dailyGoal: 1),
        progress: [learning(voda)],
        words: const [voda],
      );
      await memorizeShown(tester);

      await tester.tap(find.text('Готово на сегодня'));
      await tester.pumpAndSettle();

      expect(launcher, findsOneWidget);
    });
  });

  group('Overload', () {
    testWidgets('warns once a day after 30 new words', (tester) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(dailyGoal: 100),
        log: memorizedToday(29),
        progress: [learning(voda), learning(ruka)],
      );

      await memorizeShown(tester);
      expect(find.text('30 новых слов за день'), findsOneWidget);
      expect(find.textContaining('Завтра это даст примерно'), findsOneWidget);

      await tester.tap(find.text('Продолжить'));
      await tester.pumpAndSettle();
      expect(find.text('рука'), findsOneWidget);

      await memorizeShown(tester);
      expect(find.text('31 новое слово за день'), findsNothing);
    });

    testWidgets('«Закончить на сегодня» closes the session', (tester) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(dailyGoal: 100),
        log: memorizedToday(29),
        progress: [learning(voda), learning(ruka)],
      );
      await memorizeShown(tester);

      await tester.tap(find.text('Закончить на сегодня'));
      await tester.pumpAndSettle();

      expect(launcher, findsOneWidget);
    });
  });
}

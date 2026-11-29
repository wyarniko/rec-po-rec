import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  group('Review', () {
    testWidgets('shows which review it is and counts recalled words', (
      tester,
    ) async {
      final store = await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [dueCard(voda, reviewNumber: 3)],
      );

      expect(find.text('Повторение'), findsOneWidget);
      // Due an hour ago, half an hour after the last answer.
      expect(find.text('3-й раз · прошло 1 ч 30 мин'), findsOneWidget);
      expect(find.text('Повторено 0 из 1'), findsOneWidget);
      expect(find.text('осталось 1'), findsOneWidget);
      expect(find.text('ВСПОМНИТЕ ПО-СЕРБСКИ'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);
      expect(gradeButton('Вспомнил'), findsOneWidget);
      expect(gradeButton('Не вспомнил'), findsOneWidget);

      await showAnswer(tester);
      await grade(tester, 'Вспомнил');

      final card = store.cardOf(const CardKey('voda', Direction.production));
      expect(card.reviewNumber, 4);
      expect(card.dueAt!.isAfter(t0), isTrue);
      expect(find.text('Повторять пока нечего'), findsOneWidget);
      expect(
        find.textContaining('Всё, что пришло на повторение, вы уже вспомнили'),
        findsOneWidget,
      );
    });

    testWidgets('«не вспомнил» keeps the card until it is recalled', (
      tester,
    ) async {
      await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [
          dueCard(voda, ago: const Duration(hours: 2)),
          dueCard(ruka),
        ],
      );
      expect(find.text('вода'), findsOneWidget);

      await showAnswer(tester);
      await swipe(tester, SwipeSide.right);
      expect(find.text('рука'), findsOneWidget);
      expect(find.text('Повторено 0 из 2'), findsOneWidget);

      await showAnswer(tester);
      await swipe(tester, SwipeSide.left);
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('Повторено 1 из 2'), findsOneWidget);
    });

    testWidgets('a wrong answer advises «не вспомнил»', (tester) async {
      await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [dueCard(voda)],
      );
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();

      for (var attempt = 0; attempt < 3; attempt++) {
        await typeAnswer(tester, 'abc');
      }

      expect(
        tester.widget<GradeButtons>(find.byType(GradeButtons)).mode,
        GradeButtonsMode.adviseDontKnow,
      );
      expect(
        find.text('Ответ неверный — советуем «Не вспомнил»'),
        findsOneWidget,
      );
    });

    testWidgets('nothing to review says when the next words come', (
      tester,
    ) async {
      final later = dueCard(voda);
      await pumpSession(
        tester,
        mode: SessionMode.review,
        words: const [voda],
        progress: [
          CardProgress(
            key: later.key,
            state: LearningState.reviewing,
            reviewNumber: 2,
            dueAt: t0.add(const Duration(hours: 2, minutes: 40)),
          ),
        ],
      );

      expect(find.text('Повторять пока нечего'), findsOneWidget);
      expect(
        find.textContaining('через 2 ч 40 мин — сегодня около 12:40'),
        findsOneWidget,
      );
      // No new words either: the one action left is a look through words.
      expect(find.text('Взять новые слова'), findsNothing);
      expect(find.text('Пролистать слова'), findsOneWidget);
    });

    testWidgets('«Взять новые слова» starts selection in a review session', (
      tester,
    ) async {
      await pumpSession(tester, mode: SessionMode.review);
      expect(find.text('Повторение'), findsOneWidget);
      expect(find.text('Пролистать слова'), findsNothing);

      await tester.tap(find.text('Взять новые слова'));
      await tester.pumpAndSettle();

      expect(find.text('Отбор: выберите 2 слова, чтобы учить'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('Новые слова'), findsOneWidget);
    });

    testWidgets('the mixed mode reviews first, then selects new words', (
      tester,
    ) async {
      await pumpSession(
        tester,
        mode: SessionMode.mixed,
        progress: [dueCard(voda)],
      );
      expect(find.text('2-й раз · прошло 1 ч 30 мин'), findsOneWidget);

      await showAnswer(tester);
      await swipe(tester, SwipeSide.left);

      expect(find.text('Отбор: выберите 1 слово, чтобы учить'), findsOneWidget);
      expect(find.text('ruka'), findsOneWidget);
    });

    testWidgets('a new words session offers the reviews it left out', (
      tester,
    ) async {
      await pumpSession(tester, words: const [voda], progress: [dueCard(voda)]);
      expect(find.text('Новых слов нет'), findsOneWidget);

      await tester.tap(find.text('К повторению · 1'));
      await tester.pumpAndSettle();
      expect(find.text('2-й раз · прошло 1 ч 30 мин'), findsOneWidget);
    });
  });
}

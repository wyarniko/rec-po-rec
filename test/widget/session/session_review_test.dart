import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  group('Review', () {
    testWidgets('shows the review number and counts recalled words', (
      tester,
    ) async {
      final store = await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [dueCard(voda, reviewNumber: 3)],
      );

      expect(find.text('Повторение 3'), findsOneWidget);
      expect(find.text('повторено 0 слов'), findsOneWidget);
      expect(find.text('осталось 1'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('← Вспомнил'), findsOneWidget);
      expect(find.text('Не вспомнил →'), findsOneWidget);

      await swipe(tester, SwipeSide.left);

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

      await swipe(tester, SwipeSide.right);
      expect(find.text('рука'), findsOneWidget);
      expect(find.text('Повторение · 2'), findsOneWidget);

      await swipe(tester, SwipeSide.left);
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('повторено 1 слово'), findsOneWidget);
    });

    testWidgets('a wrong answer suggests «не вспомнил»', (tester) async {
      await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [dueCard(voda)],
      );
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();

      for (var attempt = 0; attempt < 3; attempt++) {
        await typeAnswer(tester, 'abc');
      }

      expect(find.text('Похоже, стоит повторить ещё раз'), findsOneWidget);
    });

    testWidgets('nothing to review says when the next words come', (
      tester,
    ) async {
      final later = dueCard(voda);
      await pumpSession(
        tester,
        mode: SessionMode.review,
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
      expect(find.text('Пролистать'), findsOneWidget);
    });

    testWidgets('«Взять новые слова» starts selection in a review session', (
      tester,
    ) async {
      await pumpSession(tester, mode: SessionMode.review);
      expect(find.text('Новые слова · 0'), findsOneWidget);

      await tester.tap(find.text('Взять новые слова'));
      await tester.pumpAndSettle();

      expect(find.text('ОТБОР · ПОРЦИЯ'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('Новые слова · 2'), findsOneWidget);
    });

    testWidgets('the mixed mode reviews first, then selects new words', (
      tester,
    ) async {
      await pumpSession(
        tester,
        mode: SessionMode.mixed,
        progress: [dueCard(voda)],
      );
      expect(find.text('Повторение 2'), findsOneWidget);

      await swipe(tester, SwipeSide.left);

      expect(find.text('ОТБОР · ПОРЦИЯ'), findsOneWidget);
      expect(find.text('ruka'), findsOneWidget);
    });

    testWidgets('a new words session offers the reviews it left out', (
      tester,
    ) async {
      await pumpSession(tester, words: const [voda], progress: [dueCard(voda)]);

      await tester.tap(find.text('Повторение · 0'));
      await tester.pumpAndSettle();
      expect(find.text('Ждут повторения: 1'), findsOneWidget);

      await tester.tap(find.text('Начать повторение'));
      await tester.pumpAndSettle();
      expect(find.text('Повторение 2'), findsOneWidget);
    });
  });
}

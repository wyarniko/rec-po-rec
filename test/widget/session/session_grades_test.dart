import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  group('Grade buttons', () {
    testWidgets('a press grades the card the way a swipe does', (tester) async {
      final store = await pumpSession(tester);

      final start = tester.getCenter(find.text('voda')).dx;
      await tester.tap(gradeButton('Начать учить'));
      // The card flies away to the side of the button, as after a swipe.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getCenter(find.text('voda')).dx, greaterThan(start + 50));
      await tester.pumpAndSettle();

      expect(store.stateOf('voda'), LearningState.learning);
      expect(find.text('ruka'), findsOneWidget);
      expect(find.text('voda — начать учить'), findsOneWidget);

      await grade(tester, 'Уже знаю');
      expect(store.stateOf('ruka'), LearningState.familiar);
    });

    testWidgets('in learning they wait for the answer', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );

      expect(gradeEnabled(tester, 'Запомнил'), isFalse);
      expect(gradeEnabled(tester, 'Показать ещё'), isFalse);
      expect(find.text('Сначала ответьте — потом оцените'), findsOneWidget);
      await tester.tap(gradeButton('Запомнил'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(store.stateOf('voda'), LearningState.learning);

      await showAnswer(tester);
      expect(gradeEnabled(tester, 'Запомнил'), isTrue);
      expect(find.text('или смахните карточку'), findsOneWidget);

      await grade(tester, 'Запомнил');
      expect(store.stateOf('voda'), LearningState.reviewing);
    });

    testWidgets('a swipe on a closed learning card opens it', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      // The tint under the finger says what the swipe does.
      final closed = tester.widget<SwipeCard>(find.byType(SwipeCard));
      expect(
        (closed.leftLabel, closed.rightLabel),
        ('Показать ответ', 'Показать ответ'),
      );

      await swipe(tester, SwipeSide.left);

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.learning);
      expect(store.log, isEmpty);
      final open = tester.widget<SwipeCard>(find.byType(SwipeCard));
      expect((open.leftLabel, open.rightLabel), ('Запомнил', 'Показать ещё'));

      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('voda'), LearningState.reviewing);
      expect(find.text('рука'), findsOneWidget);
    });

    testWidgets('a swipe on a closed review card opens it', (tester) async {
      final store = await pumpSession(
        tester,
        mode: SessionMode.review,
        progress: [dueCard(voda)],
      );
      expect(gradeEnabled(tester, 'Вспомнил'), isFalse);

      await swipe(tester, SwipeSide.right);

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(store.log, isEmpty);
      expect(gradeEnabled(tester, 'Не вспомнил'), isTrue);
    });

    testWidgets('options keep the grades inactive until one is picked', (
      tester,
    ) async {
      await pumpSession(tester, progress: [learning(voda), learning(ruka)]);

      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();
      expect(gradeEnabled(tester, 'Запомнил'), isFalse);

      await tester.tap(find.text('voda'));
      await tester.pumpAndSettle();
      expect(gradeEnabled(tester, 'Запомнил'), isTrue);
    });
  });

  group('Way of answering', () {
    testWidgets('the way chosen stays for the next cards', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );

      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      await typeAnswer(tester, 'voda');
      await grade(tester, 'Запомнил');

      expect(store.settings.answerMode, AnswerMode.typing);
      expect(find.text('рука'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();
      expect(store.settings.answerMode, AnswerMode.reveal);
    });

    testWidgets('a session starts with the way chosen last time', (
      tester,
    ) async {
      await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
        settings: latinSettings.copyWith(answerMode: AnswerMode.choices),
      );

      expect(find.text('voda'), findsOneWidget);
      expect(find.text('ruka'), findsOneWidget);
      expect(find.text('Показать ответ'), findsNothing);
    });

    testWidgets('selection is not affected by the way chosen', (tester) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(answerMode: AnswerMode.typing),
      );

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Показать перевод'), findsOneWidget);
    });
  });

  group('Heading', () {
    testWidgets('tabs appear only when both parts have cards', (tester) async {
      await pumpSession(
        tester,
        mode: SessionMode.mixed,
        progress: [dueCard(voda)],
      );

      expect(find.text('Повторение'), findsOneWidget);
      expect(find.text('Новые · 1'), findsOneWidget);
      expect(find.text('Повторено 0 из 1'), findsOneWidget);

      await showAnswer(tester);
      await grade(tester, 'Вспомнил');

      // Only new words are left: a title instead of the tabs.
      expect(find.text('Новые · 1'), findsNothing);
      expect(find.text('Новые слова'), findsOneWidget);
    });
  });
}

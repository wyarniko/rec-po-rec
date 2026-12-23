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

      await grade(tester, 'Уже знаю');
      expect(store.stateOf('ruka'), LearningState.familiar);
    });

    testWidgets('a closed learning card offers only the answer', (
      tester,
    ) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      expect(gradeButton('Запомнил'), findsNothing);
      expect(gradeButton('Показать ещё'), findsNothing);

      await showAnswer(tester);
      expect(find.text('Показать ответ'), findsNothing);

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

      expect(find.text('вода'), findsOneWidget);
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
      expect(gradeButton('Вспомнил'), findsNothing);

      await swipe(tester, SwipeSide.right);

      expect(find.text('вода'), findsOneWidget);
      expect(store.log, isEmpty);
      expect(gradeEnabled(tester, 'Не вспомнил'), isTrue);
    });

    testWidgets('options come without grades until one is picked', (
      tester,
    ) async {
      await pumpSession(tester, progress: [learning(voda), learning(ruka)]);

      await chooseWay(tester, 'Выбирать из четырёх');
      expect(gradeButton('Запомнил'), findsNothing);
      expect(find.text('Показать ответ'), findsNothing);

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

      await chooseWay(tester, 'Писать ответ');
      await typeAnswer(tester, 'voda');
      await grade(tester, 'Запомнил');

      expect(store.settings.answerMode, AnswerMode.typing);
      expect(find.text('рука'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);

      await chooseWay(tester, 'Вспоминать про себя');
      expect(store.settings.answerMode, AnswerMode.reveal);
      // The card stays closed: the way changes, the answer is not shown.
      expect(find.text('Показать ответ'), findsOneWidget);
      expect(find.text('ruka'), findsNothing);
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

    testWidgets('the menu ticks the way in use', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpSession(tester, progress: [learning(voda), learning(ruka)]);

      await tester.tap(find.byTooltip('Ещё действия'));
      await tester.pumpAndSettle();

      for (final (label, used) in [
        ('Писать ответ', false),
        ('Выбирать из четырёх', false),
        ('Вспоминать про себя', true),
      ]) {
        expect(
          tester.getSemantics(find.text(label)),
          isSemantics(label: label, hasCheckedState: true, isChecked: used),
        );
      }
      semantics.dispose();
    });

    testWidgets('the menu of an open card has no ways to answer', (
      tester,
    ) async {
      await pumpSession(tester, progress: [learning(voda), learning(ruka)]);
      await showAnswer(tester);

      await tester.tap(find.byTooltip('Ещё действия'));
      await tester.pumpAndSettle();

      expect(find.text('Пометить ошибку'), findsOneWidget);
      expect(find.text('Писать ответ'), findsNothing);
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
    testWidgets('a mixed session counts each part from the start', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSession(
        tester,
        mode: SessionMode.mixed,
        progress: [dueCard(voda)],
      );
      expect(find.text('0 / 1'), findsOneWidget);
      expect(find.bySemanticsLabel('Повторено 0 из 1'), findsOneWidget);

      await showAnswer(tester);
      await grade(tester, 'Вспомнил');

      // New words follow by themselves: there are no tabs to choose from.
      expect(find.text('ruka'), findsOneWidget);
      expect(find.bySemanticsLabel('Отобрано 0 из 1'), findsOneWidget);
      semantics.dispose();
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  /// A session that starts on learning: [voda] and [ruka] are learning,
  /// the other words are outside the chosen category.
  Future<void> pumpLearning(WidgetTester tester) async {
    await pumpSession(
      tester,
      words: const [voda, ruka, ponos, stolica],
      progress: [learning(voda), learning(ruka)],
    );
  }

  GradeButtonsMode gradeMode(WidgetTester tester) =>
      tester.widget<GradeButtons>(find.byType(GradeButtons)).mode;

  group('Learning by typing', () {
    testWidgets('the right word opens the card', (tester) async {
      await pumpLearning(tester);
      expect(find.text('Заучивание: запомнено 0 из 2'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);

      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      expect(find.text('Сербское слово'), findsOneWidget);
      expect(find.text('Латиницей или кириллицей'), findsOneWidget);
      expect(find.text('Попытка 1 из 3'), findsOneWidget);

      await typeAnswer(tester, 'Voda ');

      expect(find.text('Верно'), findsOneWidget);
      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('«Проверить» checks the answer like the keyboard', (
      tester,
    ) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'abc');
      await tester.tap(find.text('Проверить'));
      await tester.pumpAndSettle();

      expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
      expect(find.text('Попытка 2 из 3'), findsOneWidget);
    });

    testWidgets('three wrong answers open the card and advise «не знаю»', (
      tester,
    ) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();

      await typeAnswer(tester, 'abc');
      expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
      expect(find.text('Попытка 2 из 3'), findsOneWidget);
      await typeAnswer(tester, 'abc');
      await typeAnswer(tester, 'abc');

      expect(find.text('Неверно · 3 попытки из 3'), findsOneWidget);
      expect(find.text('Вы ввели: '), findsOneWidget);
      expect(styleOf(tester, 'abc')?.decoration, TextDecoration.lineThrough);
      expect(find.text('ПРАВИЛЬНО'), findsOneWidget);
      expect(gradeMode(tester), GradeButtonsMode.adviseDontKnow);
      expect(
        find.text('Ответ неверный — советуем «Показать ещё»'),
        findsOneWidget,
      );
    });

    testWidgets('«Подсказка» puts the next letter', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Подсказка'));
      await tester.pump();
      expect(answerText(tester), 'v');

      await tester.enterText(find.byType(TextField), 'vx');
      await tester.tap(find.text('Подсказка'));
      await tester.pump();
      expect(answerText(tester), 'vo');
    });

    testWidgets('swipes do nothing and the grades hide while typing', (
      tester,
    ) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      expect(find.byType(GradeButtons), findsNothing);

      await swipe(tester, SwipeSide.left);

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('special letters follow the script typed', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      expect(find.text('š'), findsOneWidget);

      await tester.tap(find.text('ž'));
      await tester.pump();
      expect(answerText(tester), 'ž');

      await tester.enterText(find.byType(TextField), 'в');
      await tester.pump();
      expect(find.text('љ'), findsOneWidget);
      expect(find.text('š'), findsNothing);
    });

    testWidgets('Latin without diacritics counts, except for letters', (
      tester,
    ) async {
      await pumpSession(
        tester,
        words: const [abc, letterC],
        progress: [learning(abc), learning(letterC)],
      );
      // «Буквы» first: it is the more frequent word.
      expect(find.text('проверка'), findsOneWidget);
      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      await typeAnswer(tester, 'abc');
      expect(find.text('Засчитано без диакритики'), findsOneWidget);

      await grade(tester, 'Запомнил');
      // The way of answering is kept for the next card.
      expect(find.text('ч'), findsOneWidget);
      await typeAnswer(tester, 'c');
      expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
      await typeAnswer(tester, 'č');
      expect(find.text('Верно'), findsOneWidget);
    });
  });

  group('Learning by other ways', () {
    testWidgets('«Показать ответ» opens the card at once', (tester) async {
      await pumpLearning(tester);

      await showAnswer(tester);

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('Верно'), findsNothing);
      expect(find.text('ПРАВИЛЬНО'), findsNothing);
    });

    testWidgets('a wrong option opens the card and is struck through', (
      tester,
    ) async {
      await pumpLearning(tester);

      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();
      for (final serbian in ['voda', 'ruka', 'ponos', 'stolica']) {
        expect(find.text(serbian), findsOneWidget);
      }

      await tester.tap(find.text('ruka'));
      await tester.pumpAndSettle();

      expect(find.text('Неверно'), findsOneWidget);
      expect(find.text('Вы выбрали: '), findsOneWidget);
      expect(styleOf(tester, 'ruka')?.decoration, TextDecoration.lineThrough);
      expect(find.text('Перевод: вода'), findsOneWidget);
    });

    testWidgets('the right option is confirmed', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('voda'));
      await tester.pumpAndSettle();

      expect(find.text('Верно'), findsOneWidget);
      expect(gradeMode(tester), GradeButtonsMode.normal);
    });
  });

  group('Learning grades', () {
    testWidgets('«запомнил» sends the card to review', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      await showAnswer(tester);

      await swipe(tester, SwipeSide.left);

      expect(store.stateOf('voda'), LearningState.reviewing);
      expect(find.text('рука'), findsOneWidget);
      expect(find.text('Заучивание: запомнено 1 из 2'), findsOneWidget);
      expect(store.dailyProgress().memorized, 1);
    });

    testWidgets('«показать ещё» brings the card back', (tester) async {
      final store = await pumpSession(
        tester,
        words: const [voda],
        progress: [learning(voda)],
      );
      await showAnswer(tester);

      await grade(tester, 'Показать ещё');

      expect(store.stateOf('voda'), LearningState.learning);
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('Показать ответ'), findsOneWidget);
    });

    testWidgets('a memorized portion leaves «Новых слов нет»', (tester) async {
      await pumpSession(
        tester,
        words: const [voda],
        progress: [learning(voda)],
      );
      await showAnswer(tester);

      await grade(tester, 'Запомнил');

      expect(find.text('Новых слов нет'), findsOneWidget);
      expect(find.text('Новые слова'), findsOneWidget);
    });
  });
}

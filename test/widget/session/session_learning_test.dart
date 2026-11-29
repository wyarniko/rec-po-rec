import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/core/widgets/swipe_hints.dart';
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

  group('Learning by typing', () {
    testWidgets('the right word opens the card', (tester) async {
      await pumpLearning(tester);
      expect(find.text('ЗАУЧИВАНИЕ'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);

      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();
      expect(find.text('Сербское слово'), findsOneWidget);
      expect(find.text('Попытка 1 из 3'), findsOneWidget);

      await typeAnswer(tester, 'Voda ');

      expect(find.text('Верно'), findsOneWidget);
      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('three wrong answers open the card with the mistake', (
      tester,
    ) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();

      await typeAnswer(tester, 'abc');
      expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
      expect(find.text('Попытка 2 из 3'), findsOneWidget);
      await typeAnswer(tester, 'abc');
      await typeAnswer(tester, 'abc');

      expect(find.text('Ваш ответ · 3 попытки из 3'), findsOneWidget);
      expect(styleOf(tester, 'abc')?.decoration, TextDecoration.lineThrough);
      expect(find.text('Похоже, стоит показать ещё'), findsOneWidget);
      final hints = tester.widget<SwipeHints>(find.byType(SwipeHints));
      expect(hints.mode, SwipeHintsMode.accentDontKnow);
    });

    testWidgets('«?» puts the next letter', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('?'));
      await tester.pump();
      expect(answerText(tester), 'v');

      await tester.enterText(find.byType(TextField), 'vx');
      await tester.tap(find.text('?'));
      await tester.pump();
      expect(answerText(tester), 'vo');
    });

    testWidgets('swipes do nothing while the field is open', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();

      await swipe(tester, SwipeSide.left);

      expect(find.byType(TextField), findsOneWidget);
      final hints = tester.widget<SwipeHints>(find.byType(SwipeHints));
      expect(hints.mode, SwipeHintsMode.muted);
    });

    testWidgets('special letters follow the script typed', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Ввести'));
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
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();
      await typeAnswer(tester, 'abc');
      expect(find.text('Засчитано без диакритики'), findsOneWidget);

      await swipe(tester, SwipeSide.left);
      expect(find.text('ч'), findsOneWidget);
      await tester.tap(find.text('Ввести'));
      await tester.pumpAndSettle();
      await typeAnswer(tester, 'c');
      expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
      await typeAnswer(tester, 'č');
      expect(find.text('Верно'), findsOneWidget);
    });
  });

  group('Learning by other ways', () {
    testWidgets('«Показать» opens the card at once', (tester) async {
      await pumpLearning(tester);

      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('Верно'), findsNothing);
    });

    testWidgets('a wrong option opens the card and is struck through', (
      tester,
    ) async {
      await pumpLearning(tester);

      await tester.tap(find.text('Варианты'));
      await tester.pumpAndSettle();
      for (final serbian in ['voda', 'ruka', 'ponos', 'stolica']) {
        expect(find.text(serbian), findsOneWidget);
      }

      await tester.tap(find.text('ruka'));
      await tester.pumpAndSettle();

      expect(find.text('Ваш ответ'), findsOneWidget);
      expect(styleOf(tester, 'ruka')?.decoration, TextDecoration.lineThrough);
      expect(find.text('Перевод: вода'), findsOneWidget);
    });

    testWidgets('the right option is confirmed', (tester) async {
      await pumpLearning(tester);
      await tester.tap(find.text('Варианты'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('voda'));
      await tester.pumpAndSettle();

      expect(find.text('Верно'), findsOneWidget);
      expect(find.text('Похоже, стоит показать ещё'), findsNothing);
    });
  });

  group('Learning swipes', () {
    testWidgets('«запомнил» sends the card to review', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      await swipe(tester, SwipeSide.left);

      expect(store.stateOf('voda'), LearningState.reviewing);
      expect(find.text('рука'), findsOneWidget);
      expect(find.text('1 из 2'), findsOneWidget);
      expect(store.dailyProgress().memorized, 1);
    });

    testWidgets('«показать ещё» brings the card back', (tester) async {
      final store = await pumpSession(
        tester,
        words: const [voda],
        progress: [learning(voda)],
      );
      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      await swipe(tester, SwipeSide.right);

      expect(store.stateOf('voda'), LearningState.learning);
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('Показать'), findsOneWidget);
    });

    testWidgets('a memorized portion leaves «Новых слов нет»', (tester) async {
      await pumpSession(
        tester,
        words: const [voda],
        progress: [learning(voda)],
      );
      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      await swipe(tester, SwipeSide.left);

      expect(find.text('Новых слов нет'), findsOneWidget);
      expect(find.text('Новые слова · 0'), findsOneWidget);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  group('Selection', () {
    testWidgets('shows the Serbian word and opens the translation', (
      tester,
    ) async {
      await pumpSession(tester);

      expect(find.text('Новые слова'), findsOneWidget);
      expect(find.text('Отбор: выберите 2 слова, чтобы учить'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('сущ. · ж. р.'), findsOneWidget);
      expect(find.text('вода'), findsNothing);

      await tester.tap(find.text('Показать перевод'));
      await tester.pumpAndSettle();

      expect(find.text('вода'), findsOneWidget);
      expect(find.text('Показать перевод'), findsNothing);
    });

    testWidgets('«уже знаю» makes a word familiar, «начать учить» learning', (
      tester,
    ) async {
      final store = await pumpSession(tester);

      expect(gradeButton('Уже знаю'), findsOneWidget);
      expect(gradeButton('Начать учить'), findsOneWidget);
      expect(find.text('или смахните карточку'), findsOneWidget);

      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('voda'), LearningState.familiar);
      expect(find.text('ruka'), findsOneWidget);

      await swipe(tester, SwipeSide.right);
      expect(store.stateOf('ruka'), LearningState.learning);
    });

    testWidgets('a complete portion goes on to learning', (tester) async {
      await pumpSession(tester);

      expect(find.text('0 из 2'), findsOneWidget);
      await swipe(tester, SwipeSide.right);
      expect(find.text('1 из 2'), findsOneWidget);
      await swipe(tester, SwipeSide.right);

      expect(find.text('Заучивание: запомнено 0 из 2'), findsOneWidget);
      expect(find.text('ещё 2'), findsOneWidget);
      // Production: the translation is shown, the Serbian word recalled.
      expect(find.text('ВСПОМНИТЕ ПО-СЕРБСКИ'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);
      expect(gradeButton('Запомнил'), findsOneWidget);
      expect(gradeButton('Показать ещё'), findsOneWidget);
    });

    testWidgets('a false friend explains at once why «Уже знаю» is locked', (
      tester,
    ) async {
      final store = await pumpSession(tester, words: const [slovo]);

      expect(find.text('Ложный друг'), findsOneWidget);
      expect(
        find.textContaining('Похоже на русское слово, но значит другое'),
        findsOneWidget,
      );
      expect(find.text('«Уже знаю» откроется после перевода'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(gradeEnabled(tester, 'Уже знаю'), isFalse);
      expect(gradeEnabled(tester, 'Начать учить'), isTrue);

      await swipe(tester, SwipeSide.left);
      expect(find.text('slovo'), findsOneWidget);
      expect(store.stateOf('slovo'), LearningState.newWord);
      expect(
        find.text('Сначала откройте перевод — потом «Уже знаю»'),
        findsOneWidget,
      );

      await tester.tap(find.text('Показать перевод'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.lock_outline), findsNothing);
      expect(gradeEnabled(tester, 'Уже знаю'), isTrue);

      await grade(tester, 'Уже знаю');
      expect(store.stateOf('slovo'), LearningState.familiar);
      expect(find.text('Новых слов нет'), findsOneWidget);
    });

    testWidgets('a false friend can start learning unrevealed', (tester) async {
      final store = await pumpSession(tester, words: const [slovo]);

      await grade(tester, 'Начать учить');

      expect(store.stateOf('slovo'), LearningState.learning);
    });

    testWidgets('inverted swipes swap the sides of buttons and swipes', (
      tester,
    ) async {
      final store = await pumpSession(
        tester,
        settings: latinSettings.copyWith(invertSwipes: true),
      );

      expect(
        tester.getCenter(gradeButton('Начать учить')).dx,
        lessThan(tester.getCenter(gradeButton('Уже знаю')).dx),
      );

      await swipe(tester, SwipeSide.right);
      expect(store.stateOf('voda'), LearningState.familiar);

      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('ruka'), LearningState.learning);
    });

    testWidgets('selection in Russian shows the translation first', (
      tester,
    ) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(
          selectionLanguage: SelectionLanguage.russian,
        ),
      );

      expect(find.text('вода'), findsOneWidget);
      expect(find.text('voda'), findsNothing);

      await tester.tap(find.text('Показать слово'));
      await tester.pumpAndSettle();
      expect(find.text('voda'), findsOneWidget);
    });

    testWidgets('both scripts show Cyrillic under Latin', (tester) async {
      await pumpSession(
        tester,
        settings: latinSettings.copyWith(script: ScriptMode.both),
      );

      expect(find.text('voda'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);
    });
  });
}

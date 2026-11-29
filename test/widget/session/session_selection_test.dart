import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  group('Selection', () {
    testWidgets('shows the Serbian word and opens the translation on tap', (
      tester,
    ) async {
      await pumpSession(tester);

      expect(find.text('ОТБОР · ПОРЦИЯ'), findsOneWidget);
      expect(find.text('Новые слова · 2'), findsOneWidget);
      expect(find.text('voda'), findsOneWidget);
      expect(find.text('сущ. · ж. р.'), findsOneWidget);
      expect(find.text('вода'), findsNothing);

      await tester.tap(find.text('Нажмите, чтобы открыть перевод'));
      await tester.pumpAndSettle();

      expect(find.text('вода'), findsOneWidget);
      expect(find.text('Нажмите, чтобы открыть перевод'), findsNothing);
    });

    testWidgets('«уже знаю» makes a word familiar, «начать учить» learning', (
      tester,
    ) async {
      final store = await pumpSession(tester);

      expect(find.text('← Уже знаю'), findsOneWidget);
      expect(find.text('Начать учить →'), findsOneWidget);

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

      expect(find.text('ЗАУЧИВАНИЕ'), findsOneWidget);
      expect(find.text('0 из 2'), findsOneWidget);
      // Production: the translation is shown, the Serbian word recalled.
      expect(find.text('вода'), findsOneWidget);
      expect(find.text('← Запомнил'), findsOneWidget);
      expect(find.text('Показать ещё →'), findsOneWidget);
    });

    testWidgets('a false friend is not dismissed before it is revealed', (
      tester,
    ) async {
      final store = await pumpSession(tester, words: const [slovo]);

      expect(find.text('Ложный друг'), findsOneWidget);
      await swipe(tester, SwipeSide.left);

      expect(find.text('slovo'), findsOneWidget);
      expect(store.stateOf('slovo'), LearningState.newWord);
      expect(find.textContaining('нельзя отсеять вслепую'), findsOneWidget);

      await tester.tap(find.text('Нажмите, чтобы открыть перевод'));
      await tester.pumpAndSettle();
      expect(find.textContaining('теперь работает'), findsOneWidget);

      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('slovo'), LearningState.familiar);
      expect(find.text('Новых слов нет'), findsOneWidget);
    });

    testWidgets('a false friend can start learning unrevealed', (tester) async {
      final store = await pumpSession(tester, words: const [slovo]);

      await swipe(tester, SwipeSide.right);

      expect(store.stateOf('slovo'), LearningState.learning);
    });

    testWidgets('inverted swipes swap the sides and their labels', (
      tester,
    ) async {
      final store = await pumpSession(
        tester,
        settings: latinSettings.copyWith(invertSwipes: true),
      );

      expect(find.text('← Начать учить'), findsOneWidget);
      expect(find.text('Уже знаю →'), findsOneWidget);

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

      await tester.tap(find.text('Нажмите, чтобы открыть слово'));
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

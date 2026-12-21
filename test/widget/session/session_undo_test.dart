import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  Finder undoIcon() => find.byTooltip('Отменить последнюю оценку');

  /// «Отменить» in the line of the last grade.
  Finder undoLine() => find.widgetWithText(TextButton, 'Отменить');

  bool undoEnabled(WidgetTester tester) =>
      tester
          .widget<GlassIconButton>(
            find.ancestor(
              of: undoIcon(),
              matching: find.byType(GlassIconButton),
            ),
          )
          .onPressed !=
      null;

  group('Undo', () {
    testWidgets('the last grade is named, with «Отменить» beside it', (
      tester,
    ) async {
      final store = await pumpSession(tester);
      expect(undoEnabled(tester), isFalse);
      expect(undoLine(), findsNothing);

      await swipe(tester, SwipeSide.right);
      expect(find.text('voda — начать учить'), findsOneWidget);
      expect(find.text('ruka'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.learning);

      await tester.tap(undoLine());
      await tester.pumpAndSettle();

      expect(find.text('voda'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.newWord);
      expect(store.log, isEmpty);
      expect(undoEnabled(tester), isFalse);
      expect(undoLine(), findsNothing);
    });

    testWidgets('the icon at the top undoes too', (tester) async {
      final store = await pumpSession(tester);
      await grade(tester, 'Уже знаю');
      expect(find.text('voda — уже знаю'), findsOneWidget);

      await tester.tap(undoIcon());
      await tester.pumpAndSettle();

      expect(store.stateOf('voda'), LearningState.newWord);
      expect(find.text('voda'), findsOneWidget);
    });

    testWidgets('returns an open card as it was', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      await showAnswer(tester);
      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('voda'), LearningState.reviewing);
      expect(store.dailyProgress().memorized, 1);
      expect(find.text('voda — запомнил'), findsOneWidget);

      await tester.tap(undoLine());
      await tester.pumpAndSettle();

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.learning);
      expect(store.dailyProgress().memorized, 0);
    });

    testWidgets('takes grades back one by one', (tester) async {
      final store = await pumpSession(tester);
      await swipe(tester, SwipeSide.left);
      await swipe(tester, SwipeSide.right);
      expect(find.text('ruka — начать учить'), findsOneWidget);

      await tester.tap(undoLine());
      await tester.pumpAndSettle();
      expect(find.text('ruka'), findsOneWidget);
      expect(store.stateOf('ruka'), LearningState.newWord);
      expect(find.text('voda — уже знаю'), findsOneWidget);

      await tester.tap(undoLine());
      await tester.pumpAndSettle();
      expect(find.text('voda'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.newWord);
    });
  });
}

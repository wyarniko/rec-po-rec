import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'session_test_support.dart';

void main() {
  Finder undoButton() => find.byTooltip('Отменить');

  bool undoEnabled(WidgetTester tester) =>
      tester
          .widget<IconButton>(
            find.ancestor(of: undoButton(), matching: find.byType(IconButton)),
          )
          .onPressed !=
      null;

  group('Undo', () {
    testWidgets('brings the last card back and takes its swipe back', (
      tester,
    ) async {
      final store = await pumpSession(tester);
      expect(undoEnabled(tester), isFalse);

      await swipe(tester, SwipeSide.right);
      expect(find.text('ruka'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.learning);

      await tester.tap(undoButton());
      await tester.pumpAndSettle();

      expect(find.text('voda'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.newWord);
      expect(store.log, isEmpty);
      expect(undoEnabled(tester), isFalse);
    });

    testWidgets('returns an open card as it was', (tester) async {
      final store = await pumpSession(
        tester,
        progress: [learning(voda), learning(ruka)],
      );
      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();
      await swipe(tester, SwipeSide.left);
      expect(store.stateOf('voda'), LearningState.reviewing);
      expect(store.dailyProgress().memorized, 1);

      await tester.tap(undoButton());
      await tester.pumpAndSettle();

      expect(find.text('Перевод: вода'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.learning);
      expect(store.dailyProgress().memorized, 0);
    });

    testWidgets('takes swipes back one by one', (tester) async {
      final store = await pumpSession(tester);
      await swipe(tester, SwipeSide.left);
      await swipe(tester, SwipeSide.right);

      await tester.tap(undoButton());
      await tester.pumpAndSettle();
      expect(find.text('ruka'), findsOneWidget);
      expect(store.stateOf('ruka'), LearningState.newWord);

      await tester.tap(undoButton());
      await tester.pumpAndSettle();
      expect(find.text('voda'), findsOneWidget);
      expect(store.stateOf('voda'), LearningState.newWord);
    });
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

import 'pump_themed.dart';

/// Width of the card under test: the threshold is 90 px.
const double _cardWidth = 300;

/// Sides reported by `onSwiped` and `onBlocked`.
typedef _Probe = ({List<SwipeSide> swiped, List<SwipeSide> blocked});

Future<_Probe> _pumpCard(
  WidgetTester tester, {
  bool enabled = true,
  bool Function(SwipeSide side)? canSwipe,
  SwipeCardController? controller,
}) async {
  final probe = (swiped: <SwipeSide>[], blocked: <SwipeSide>[]);
  await pumpThemed(
    tester,
    SizedBox(
      width: _cardWidth,
      height: 400,
      child: SwipeCard(
        leftLabel: 'знаю',
        rightLabel: 'не знаю',
        onSwiped: probe.swiped.add,
        onBlocked: probe.blocked.add,
        enabled: enabled,
        canSwipe: canSwipe,
        controller: controller,
        child: const CardSurface(child: Text('voda')),
      ),
    ),
  );

  return probe;
}

Finder get _card => find.byType(CardSurface);

void main() {
  group('SwipeCard', () {
    testWidgets('a drag past the threshold swipes to that side', (
      tester,
    ) async {
      final probe = await _pumpCard(tester);
      final home = tester.getRect(_card);

      await tester.drag(_card, const Offset(-200, 0));
      await tester.pumpAndSettle();
      await tester.drag(_card, const Offset(200, 0));
      await tester.pumpAndSettle();

      expect(probe.swiped, [SwipeSide.left, SwipeSide.right]);
      expect(tester.getRect(_card), home);
    });

    testWidgets('a short drag springs the card back', (tester) async {
      final probe = await _pumpCard(tester);
      final home = tester.getRect(_card);

      await tester.drag(_card, const Offset(-60, 0));
      await tester.pump();
      expect(tester.getRect(_card).left, lessThan(home.left));

      await tester.pumpAndSettle();
      expect(probe.swiped, isEmpty);
      expect(tester.getRect(_card), home);
    });

    testWidgets('a fast fling swipes even a short drag', (tester) async {
      final probe = await _pumpCard(tester);

      await tester.fling(_card, const Offset(60, 0), 2000);
      await tester.pumpAndSettle();

      expect(probe.swiped, [SwipeSide.right]);
    });

    testWidgets('a fling back towards the centre cancels the swipe', (
      tester,
    ) async {
      final probe = await _pumpCard(tester);
      final home = tester.getRect(_card);

      // Slowly past the threshold to the right, then a fast flick back.
      final gesture = await tester.startGesture(tester.getCenter(_card));
      await gesture.moveBy(
        const Offset(150, 0),
        timeStamp: const Duration(milliseconds: 100),
      );
      await gesture.moveBy(
        const Offset(50, 0),
        timeStamp: const Duration(milliseconds: 600),
      );
      for (final step in [610, 620]) {
        await gesture.moveBy(
          const Offset(-20, 0),
          timeStamp: Duration(milliseconds: step),
        );
      }
      await gesture.up(timeStamp: const Duration(milliseconds: 625));
      await tester.pumpAndSettle();

      expect(probe.swiped, isEmpty);
      expect(tester.getRect(_card), home);
    });

    testWidgets('shows the meaning of the side the card moves to', (
      tester,
    ) async {
      await _pumpCard(tester);
      expect(find.text('знаю'), findsNothing);

      final gesture = await tester.startGesture(tester.getCenter(_card));
      await gesture.moveBy(const Offset(-40, 0));
      await gesture.moveBy(const Offset(-60, 0));
      await tester.pump();
      expect(find.text('знаю'), findsOneWidget);
      expect(find.text('не знаю'), findsNothing);

      await gesture.moveBy(const Offset(160, 0));
      await tester.pump();
      expect(find.text('не знаю'), findsOneWidget);

      await gesture.moveBy(const Offset(-100, 0));
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a disabled card ignores drags', (tester) async {
      final probe = await _pumpCard(tester, enabled: false);
      final home = tester.getRect(_card);

      await tester.drag(_card, const Offset(-200, 0));
      await tester.pump();

      expect(tester.getRect(_card), home);
      await tester.pumpAndSettle();
      expect(probe.swiped, isEmpty);
    });

    testWidgets('a forbidden side returns the card and reports the block', (
      tester,
    ) async {
      final probe = await _pumpCard(
        tester,
        canSwipe: (side) => side == SwipeSide.right,
      );
      final home = tester.getRect(_card);

      await tester.drag(_card, const Offset(-200, 0));
      await tester.pumpAndSettle();

      expect(probe.swiped, isEmpty);
      expect(probe.blocked, [SwipeSide.left]);
      expect(tester.getRect(_card), home);

      await tester.drag(_card, const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(probe.swiped, [SwipeSide.right]);
    });

    testWidgets('the controller swipes from code and respects canSwipe', (
      tester,
    ) async {
      final controller = SwipeCardController();
      final probe = await _pumpCard(
        tester,
        controller: controller,
        canSwipe: (side) => side == SwipeSide.left,
      );
      expect(controller.isAttached, isTrue);

      unawaited(controller.swipe(SwipeSide.left));
      await tester.pumpAndSettle();
      unawaited(controller.swipe(SwipeSide.right));
      await tester.pumpAndSettle();

      expect(probe.swiped, [SwipeSide.left]);
      expect(probe.blocked, [SwipeSide.right]);
    });

    testWidgets('the controller brings the card back from a side', (
      tester,
    ) async {
      final controller = SwipeCardController();
      await _pumpCard(tester, controller: controller);
      final home = tester.getRect(_card);

      unawaited(controller.returnFrom(SwipeSide.right));
      await tester.pump();
      expect(tester.getRect(_card).left, greaterThan(home.right));

      await tester.pumpAndSettle();
      expect(tester.getRect(_card), home);
    });

    testWidgets('the controller detaches when the card goes away', (
      tester,
    ) async {
      final controller = SwipeCardController();
      await _pumpCard(tester, controller: controller);

      await pumpThemed(tester, const SizedBox());

      expect(controller.isAttached, isFalse);
    });
  });
}

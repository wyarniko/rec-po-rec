import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/swipe_hints.dart';

import 'pump_themed.dart';

const AppPalette _palette = AppPalette.light;
const _left = '← знаю';
const _right = 'не знаю →';

Color? _colorOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style?.color;

/// A «не знаю» pill around [text].
Finder _pillAround(String text) => find.ancestor(
  of: find.text(text),
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).color ==
            _palette.dontKnowContainer,
  ),
);

void main() {
  group('SwipeHints', () {
    testWidgets('shows both meanings with arrows in their colors', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const SwipeHints(leftLabel: 'знаю', rightLabel: 'не знаю'),
      );

      expect(_colorOf(tester, _left), _palette.know);
      expect(_colorOf(tester, _right), _palette.dontKnow);
      expect(_pillAround(_right), findsNothing);
    });

    testWidgets('inverted swipes swap the colors', (tester) async {
      await pumpThemed(
        tester,
        const SwipeHints(
          leftLabel: 'не знаю',
          rightLabel: 'знаю',
          inverted: true,
        ),
      );

      expect(_colorOf(tester, '← не знаю'), _palette.dontKnow);
      expect(_colorOf(tester, 'знаю →'), _palette.know);
    });

    testWidgets('muted hints lose the colors of their meanings', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const SwipeHints(
          leftLabel: 'знаю',
          rightLabel: 'не знаю',
          mode: SwipeHintsMode.muted,
        ),
      );

      final muted = AppTheme.light.colorScheme.onSurfaceVariant.withValues(
        alpha: 0.5,
      );
      expect(_colorOf(tester, _left), muted);
      expect(_colorOf(tester, _right), muted);
    });

    testWidgets('the accent puts «не знаю» in a pill', (tester) async {
      await pumpThemed(
        tester,
        const SwipeHints(
          leftLabel: 'запомнил',
          rightLabel: 'показать ещё',
          mode: SwipeHintsMode.accentDontKnow,
        ),
      );

      expect(_pillAround('показать ещё →'), findsOneWidget);
      expect(_pillAround('← запомнил'), findsNothing);
    });

    testWidgets('the accent follows «не знаю» to the left when inverted', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const SwipeHints(
          leftLabel: 'показать ещё',
          rightLabel: 'запомнил',
          mode: SwipeHintsMode.accentDontKnow,
          inverted: true,
        ),
      );

      expect(_pillAround('← показать ещё'), findsOneWidget);
      expect(_pillAround('запомнил →'), findsNothing);
    });
  });
}

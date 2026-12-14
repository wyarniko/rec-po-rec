import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/glass_lens_row.dart';

import 'pump_themed.dart';

Widget _row(int selected) => SizedBox(
  width: 300,
  height: 48,
  child: GlassLensRow(
    selected: selected,
    children: const [Text('Повторение'), Text('Новые')],
  ),
);

/// Left edge of the lens.
double _lensLeft(WidgetTester tester) => tester
    .getTopLeft(
      find.descendant(
        of: find.byType(AnimatedAlign),
        matching: find.byType(DecoratedBox),
      ),
    )
    .dx;

void main() {
  group('GlassLensRow', () {
    testWidgets('the lens flows to the selected segment', (tester) async {
      await pumpThemed(tester, _row(0));
      final first = _lensLeft(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Center(child: _row(1))),
        ),
      );
      await tester.pump(GlassLensRow.duration ~/ 4);
      final midway = _lensLeft(tester);
      await tester.pumpAndSettle();
      final second = _lensLeft(tester);

      expect(second - first, greaterThan(100));
      expect(midway, greaterThan(first));
      expect(midway, lessThan(second + 20));
    });

    testWidgets('with animations off the lens jumps', (tester) async {
      Widget still(int selected) => MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(body: Center(child: _row(selected))),
        ),
      );
      await tester.pumpWidget(still(0));
      final first = _lensLeft(tester);

      await tester.pumpWidget(still(1));
      await tester.pump();

      expect(_lensLeft(tester) - first, greaterThan(100));
    });
  });
}

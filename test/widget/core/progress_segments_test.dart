import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/progress_segments.dart';

import 'pump_themed.dart';

Finder _segmentsOf(Color color) => find.byWidgetPredicate(
  (widget) =>
      widget is DecoratedBox &&
      widget.decoration is BoxDecoration &&
      (widget.decoration as BoxDecoration).color == color,
);

void main() {
  final scheme = AppTheme.light.colorScheme;

  group('ProgressSegments', () {
    testWidgets('fills the done segments and shows the caption', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const SizedBox(width: 300, child: ProgressSegments(done: 2, total: 5)),
      );

      expect(find.text('2 из 5'), findsOneWidget);
      expect(_segmentsOf(scheme.primary), findsNWidgets(2));
      expect(_segmentsOf(scheme.outlineVariant), findsNWidgets(3));
    });

    testWidgets('never shows more than the total', (tester) async {
      await pumpThemed(
        tester,
        const SizedBox(width: 300, child: ProgressSegments(done: 7, total: 5)),
      );

      expect(find.text('5 из 5'), findsOneWidget);
    });

    testWidgets('leaves the caption to the screen when asked', (tester) async {
      await pumpThemed(
        tester,
        const SizedBox(
          width: 300,
          child: ProgressSegments(done: 1, total: 3, showCount: false),
        ),
      );

      expect(find.text('1 из 3'), findsNothing);
      expect(_segmentsOf(scheme.primary), findsOneWidget);
    });
  });
}

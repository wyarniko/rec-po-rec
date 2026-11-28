import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';

import 'pump_themed.dart';

void main() {
  group('EmptyState', () {
    testWidgets('shows the title, the message and both buttons', (
      tester,
    ) async {
      final taps = <String>[];
      await pumpThemed(
        tester,
        EmptyState(
          title: 'Повторять нечего',
          message: 'Следующие слова появятся позже',
          actionLabel: 'Учить новые',
          onAction: () => taps.add('main'),
          secondaryActionLabel: 'На главную',
          onSecondaryAction: () => taps.add('second'),
        ),
      );

      expect(find.text('Повторять нечего'), findsOneWidget);
      expect(find.text('Следующие слова появятся позже'), findsOneWidget);
      await tester.tap(find.text('Учить новые'));
      await tester.tap(find.text('На главную'));

      expect(taps, ['main', 'second']);
    });

    testWidgets('has no buttons without labels', (tester) async {
      await pumpThemed(tester, const EmptyState(title: 'Пусто'));

      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });
  });
}

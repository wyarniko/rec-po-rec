import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';

import '../shell/shell_test_support.dart';

void main() {
  testWidgets('Tatoeba: CC BY 2.0 FR, authors are named in the data', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const SourcesScreen());

    final tatoeba = find.ancestor(
      of: find.text('Tatoeba'),
      matching: find.byType(ListTile),
    );
    await tester.scrollUntilVisible(
      tatoeba,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final subtitle = find.descendant(
      of: tatoeba,
      matching: find.textContaining('Лицензия: CC BY 2.0 FR'),
    );
    expect(subtitle, findsOneWidget);
    expect(
      find.descendant(
        of: tatoeba,
        matching: find.textContaining('Автор и номер каждого предложения'),
      ),
      findsOneWidget,
    );
  });
}

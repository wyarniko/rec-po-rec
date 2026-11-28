import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/forms_block.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';

import 'pump_themed.dart';

const _table = FormTable(
  title: 'Падежи',
  columns: ['ед. ч.', 'мн. ч.'],
  rows: [
    FormRow(label: 'им.', values: ['abc', 'abd']),
    FormRow(label: 'род.', values: ['abe', '']),
  ],
);

Future<void> _pumpForms(
  WidgetTester tester,
  List<FormTable> tables, {
  ScriptMode script = ScriptMode.both,
}) => pumpThemed(
  tester,
  SingleChildScrollView(
    child: FormsBlock(tables: tables, script: script),
  ),
);

void main() {
  group('FormsBlock', () {
    testWidgets('draws nothing without tables', (tester) async {
      await _pumpForms(tester, const []);

      expect(find.text(FormsBlock.title), findsNothing);
    });

    testWidgets('opens the tables on tap', (tester) async {
      await _pumpForms(tester, const [_table]);
      expect(find.text(FormsBlock.title), findsOneWidget);
      expect(find.text('abc'), findsNothing);

      await tester.tap(find.text(FormsBlock.title));
      await tester.pumpAndSettle();

      expect(find.text('Падежи'), findsOneWidget);
      expect(find.text('мн. ч.'), findsOneWidget);
      expect(find.text('род.'), findsOneWidget);
      expect(find.text('abd'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('shows cells in Cyrillic when the script says so', (
      tester,
    ) async {
      await _pumpForms(tester, const [_table], script: ScriptMode.cyrillicOnly);

      await tester.tap(find.text(FormsBlock.title));
      await tester.pumpAndSettle();

      expect(find.text('абц'), findsOneWidget);
      expect(find.text('abc'), findsNothing);
    });
  });
}

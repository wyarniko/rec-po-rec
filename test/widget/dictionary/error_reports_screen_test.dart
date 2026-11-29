import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/features/dictionary/error_reports_screen.dart';

import 'dictionary_test_app.dart';

void main() {
  group('ErrorReportsScreen', () {
    testWidgets('lists the marked words and exports them as a file', (
      tester,
    ) async {
      final store = await loadStore(clock: FixedClock(DateTime(2026, 11, 28)));
      await store.reportError(
        ErrorReport(
          wordId: 'voda',
          at: DateTime(2026, 11, 27, 9, 5),
          comment: 'перевод; неточный',
        ),
      );
      await store.reportError(
        ErrorReport(wordId: 'stolica', at: DateTime(2026, 11, 27, 18, 30)),
      );
      final saved = <String, String>{};
      await pumpScreen(
        tester,
        store,
        ErrorReportsScreen(
          saveFile: (name, content) async {
            saved[name] = content;

            return true;
          },
        ),
      );

      expect(find.text('voda'), findsOneWidget);
      expect(find.text('перевод; неточный'), findsOneWidget);
      expect(find.text('27.11.2026, 09:05'), findsOneWidget);
      expect(find.text('Без комментария'), findsOneWidget);

      await tester.tap(find.text('Выгрузить файлом'));
      await tester.pumpAndSettle();

      expect(saved.keys, ['rec-po-rec-oshibki-2026-11-28.csv']);
      expect(
        saved.values.single,
        'id;слово;перевод;комментарий;дата\n'
        'voda;voda;вода;"перевод; неточный";2026-11-27 09:05\n'
        'stolica;stolica;стул;;2026-11-27 18:30\n',
      );
      expect(find.text('Файл сохранён'), findsOneWidget);
    });

    testWidgets('a mark can be removed', (tester) async {
      final store = await loadStore();
      await store.reportError(ErrorReport(wordId: 'voda', at: DateTime(2026)));
      await pumpScreen(tester, store, const ErrorReportsScreen());

      await tester.tap(find.byTooltip('Снять пометку'));
      await tester.pumpAndSettle();

      expect(store.errorReports, isEmpty);
      expect(find.text('Ошибок не помечено'), findsOneWidget);
    });
  });
}

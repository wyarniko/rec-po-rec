import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';

void main() {
  testWidgets('app starts and shows its name', (tester) async {
    await tester.pumpWidget(const RecPoRecApp());

    expect(find.text(RecPoRecApp.title), findsOneWidget);
  });
}

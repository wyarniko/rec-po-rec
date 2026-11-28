import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rec_po_rec/features/shell/app_shell.dart';
import 'package:rec_po_rec/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches on a device', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
  });
}

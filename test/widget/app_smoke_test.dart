import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';

void main() {
  testWidgets('app starts and loads its data', (tester) async {
    final store = AppStore(memoryAppServices());
    await tester.pumpWidget(
      RecPoRecApp(store: store, speech: SilentSpeechService()),
    );
    await tester.runAsync(store.load);
    await tester.pumpAndSettle();

    expect(store.isReady, isTrue);
  });
}

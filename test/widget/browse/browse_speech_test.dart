import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_options.dart';
import 'package:rec_po_rec/features/browse/browse_screen.dart';

import '../shell/shell_test_support.dart';

/// Speech in «Пролистать»: the next word is prepared only when words are
/// spoken at once, and a card's sound gives way when the card goes.
void main() {
  Future<RecordingSpeech> open(
    WidgetTester tester, {
    required bool autoSpeak,
  }) async {
    final speech = RecordingSpeech();
    await pumpScreen(
      tester,
      await testStore(),
      BrowseScreen(
        words: testWords.take(2).toList(),
        options: BrowseOptions(
          states: LearningState.values.toSet(),
          categoryIds: const {'first-words'},
          autoSpeak: autoSpeak,
        ),
      ),
      speech: speech,
    );
    await tester.pumpAndSettle();

    return speech;
  }

  testWidgets('speaking at once prepares the next word', (tester) async {
    final speech = await open(tester, autoSpeak: true);

    expect(speech.spoken, ['voda']);
    expect(speech.prepared, ['ruka']);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();

    expect(speech.stops, 1);
    expect(speech.spoken, ['voda', 'ruka']);
    expect(speech.prepared, ['ruka']);
  });

  testWidgets('without speaking at once nothing is prepared', (tester) async {
    final speech = await open(tester, autoSpeak: false);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();

    expect(speech.stops, 1);
    expect(speech.spoken, isEmpty);
    expect(speech.prepared, isEmpty);
  });
}

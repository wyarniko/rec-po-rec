import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

import 'session_test_support.dart';

/// Speech on the session screen: preparation ahead with «озвучивать
/// сразу», and the sound of a card cut short when it goes.
void main() {
  testWidgets('with «озвучивать сразу» the next word is prepared ahead', (
    tester,
  ) async {
    final speech = RecordingSpeech();
    await pumpSession(
      tester,
      speech: speech,
      settings: latinSettings.copyWith(autoSpeak: true),
    );

    // The word on screen first, so that it is not kept waiting.
    expect(speech.prepared, ['voda', 'ruka']);
    expect(speech.spoken, ['voda']);

    await swipe(tester, SwipeSide.left);

    expect(speech.spoken, ['voda', 'ruka']);
    expect(speech.prepared, ['voda', 'ruka', 'ruka']);
  });

  testWidgets('in learning the next card of the portion is prepared', (
    tester,
  ) async {
    final speech = RecordingSpeech();
    await pumpSession(
      tester,
      speech: speech,
      progress: [learning(voda), learning(ruka)],
      settings: latinSettings.copyWith(autoSpeak: true),
    );

    expect(speech.prepared, hasLength(2));
    expect(speech.prepared.toSet(), {'voda', 'ruka'});
    // Production: nothing is spoken before the word is revealed.
    expect(speech.spoken, isEmpty);
  });

  testWidgets('without «озвучивать сразу» nothing is prepared', (tester) async {
    final speech = RecordingSpeech();
    await pumpSession(tester, speech: speech);

    await tester.tap(find.byTooltip('Озвучить'));
    await swipe(tester, SwipeSide.left);

    expect(speech.spoken, ['voda']);
    expect(speech.prepared, isEmpty);
  });

  testWidgets('the sound gives way when the card changes or closes', (
    tester,
  ) async {
    final speech = RecordingSpeech();
    await pumpSession(tester, speech: speech);
    expect(speech.stops, 0);

    await swipe(tester, SwipeSide.left);
    expect(speech.stops, 1);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(launcher, findsOneWidget);
    expect(speech.stops, 2);
  });
}

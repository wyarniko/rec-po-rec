import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';

import 'pump_themed.dart';

void main() {
  group('SpeakButton', () {
    testWidgets('is hidden without a callback', (tester) async {
      await pumpThemed(tester, const SpeakButton(onPressed: null));

      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('speaks on tap and has a label', (tester) async {
      var taps = 0;
      await pumpThemed(tester, SpeakButton(onPressed: () => taps += 1));

      await tester.tap(find.byTooltip('Озвучить'));

      expect(taps, 1);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows a spinner while the sound is prepared', (tester) async {
      var taps = 0;
      await pumpThemed(
        tester,
        SpeakButton(onPressed: () => taps += 1, preparing: true),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byIcon(Icons.volume_up), findsNothing);
      expect(find.byTooltip('Озвучить'), findsNothing);

      // The tooltip is what TalkBack reads for the button.
      await tester.tap(find.byTooltip('Готовим озвучку…'));

      expect(taps, 1);
    });
  });
}

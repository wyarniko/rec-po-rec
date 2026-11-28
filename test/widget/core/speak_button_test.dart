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
    });
  });
}

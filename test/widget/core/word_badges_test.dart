import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';

import 'pump_themed.dart';

void main() {
  group('WordBadges', () {
    testWidgets('shows both marks', (tester) async {
      await pumpThemed(
        tester,
        const WordBadges(falseFriend: true, translationUnverified: true),
      );

      expect(find.text('Ложный друг'), findsOneWidget);
      expect(find.text('Перевод не проверен'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('Ложный друг')).style?.color,
        AppPalette.light.falseFriend,
      );
    });

    testWidgets('shows only the marks the word has', (tester) async {
      await pumpThemed(tester, const WordBadges(translationUnverified: true));

      expect(find.text('Ложный друг'), findsNothing);
      expect(find.text('Перевод не проверен'), findsOneWidget);
    });

    testWidgets('draws nothing without marks', (tester) async {
      await pumpThemed(tester, const WordBadges());

      expect(find.byType(Text), findsNothing);
    });
  });
}

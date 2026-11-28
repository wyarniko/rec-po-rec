import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

import 'pump_themed.dart';

bool _underlined(TextStyle style) =>
    style.decoration == TextDecoration.underline;

void main() {
  final primary = AppTheme.light.colorScheme.primary;

  group('SerbianWordText', () {
    testWidgets('both scripts: Latin and Cyrillic below', (tester) async {
      await pumpThemed(tester, const SerbianWordText('voda'));

      expect(find.text('voda'), findsOneWidget);
      expect(find.text('вода'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('вода')).dy,
        greaterThan(tester.getTopLeft(find.text('voda')).dy),
      );
    });

    testWidgets('Latin only shows one line', (tester) async {
      await pumpThemed(
        tester,
        const SerbianWordText('voda', script: ScriptMode.latinOnly),
      );

      expect(find.text('voda'), findsOneWidget);
      expect(find.text('вода'), findsNothing);
    });

    testWidgets('Cyrillic only shows one line', (tester) async {
      await pumpThemed(
        tester,
        const SerbianWordText('voda', script: ScriptMode.cyrillicOnly),
      );

      expect(find.text('вода'), findsOneWidget);
      expect(find.text('voda'), findsNothing);
    });

    testWidgets('marks the stressed vowel in both scripts', (tester) async {
      await pumpThemed(tester, const SerbianWordText('ruka', stressIndex: 1));

      final latin = styledSpan(tester, 'ruka', _underlined);
      expect(latin.text, 'u');
      expect(latin.style?.color, primary);
      expect(styledSpan(tester, 'рука', _underlined).text, 'у');
    });

    testWidgets('maps the stress over a digraph in Cyrillic', (tester) async {
      await pumpThemed(
        tester,
        const SerbianWordText(
          'lja',
          stressIndex: 2,
          script: ScriptMode.cyrillicOnly,
        ),
      );

      expect(styledSpan(tester, 'ља', _underlined).text, 'а');
    });

    testWidgets('shows no stress when the setting is off or data is missing', (
      tester,
    ) async {
      await pumpThemed(
        tester,
        const Column(
          children: [
            SerbianWordText(
              'voda',
              stressIndex: 1,
              showStress: false,
              script: ScriptMode.latinOnly,
            ),
            SerbianWordText('ruka', script: ScriptMode.latinOnly),
          ],
        ),
      );

      expect(tester.widget<Text>(find.text('voda')).data, 'voda');
      expect(tester.widget<Text>(find.text('ruka')).data, 'ruka');
    });
  });
}

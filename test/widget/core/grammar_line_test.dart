import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import 'pump_themed.dart';

const _pisati = Word(
  id: 'pisati',
  serbian: 'pisati',
  translation: 'писать',
  frequencyRank: 1,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.imperfective,
  aspectPairId: 'napisati',
);

const _napisati = Word(
  id: 'napisati',
  serbian: 'napisati',
  translation: 'написать',
  frequencyRank: 2,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.perfective,
  aspectPairId: 'pisati',
);

void main() {
  group('GrammarLine', () {
    testWidgets('a noun shows its part of speech and gender', (tester) async {
      await pumpThemed(
        tester,
        const GrammarLine(
          word: Word(
            id: 'stolica',
            serbian: 'stolica',
            translation: 'стул',
            frequencyRank: 1,
            partOfSpeech: PartOfSpeech.noun,
            gender: Gender.feminine,
          ),
        ),
      );

      expect(find.text('сущ. · ж. р.'), findsOneWidget);
    });

    testWidgets('a verb shows its aspect and a link to the pair', (
      tester,
    ) async {
      final opened = <String>[];
      await pumpThemed(
        tester,
        GrammarLine(
          word: _pisati,
          aspectPair: _napisati,
          onAspectPairTap: opened.add,
        ),
      );

      expect(find.text('глагол · несов. вид'), findsOneWidget);
      expect(find.text(' · пара: '), findsOneWidget);
      await tester.tap(find.text('napisati'));

      expect(opened, ['napisati']);
    });

    testWidgets('Serbian parts follow the Cyrillic script', (tester) async {
      await pumpThemed(
        tester,
        const GrammarLine(
          word: Word(
            id: 'abc',
            serbian: 'abc',
            translation: 'абв',
            frequencyRank: 1,
            partOfSpeech: PartOfSpeech.verb,
            aspect: Aspect.perfective,
            firstPerson: 'abd',
          ),
          aspectPair: _pisati,
          script: ScriptMode.cyrillicOnly,
        ),
      );

      expect(find.text('писати'), findsOneWidget);
      expect(find.text(' · 1 л.: абд'), findsOneWidget);
    });

    testWidgets('a phrase has no grammar line', (tester) async {
      await pumpThemed(
        tester,
        const GrammarLine(
          word: Word(
            id: 'dobar-dan',
            serbian: 'Dobar dan',
            translation: 'добрый день',
            frequencyRank: 1,
          ),
        ),
      );

      expect(find.byType(Text), findsNothing);
    });

    test('every part of speech has an abbreviation', () {
      expect(
        GrammarLine.partOfSpeechLabels.keys,
        unorderedEquals(PartOfSpeech.values),
      );
    });
  });
}

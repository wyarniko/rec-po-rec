import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/reference/letter_table.dart';
import 'package:rec_po_rec/features/reference/serbian_letter.dart';

import '../shell/shell_test_support.dart';

void main() {
  test('the table has the 30 letters of the alphabet', () {
    final letters = [
      ...SerbianLetter.notInRussian,
      ...SerbianLetter.asInRussian,
    ];

    expect(letters, hasLength(30));
    expect({for (final letter in letters) letter.latin}, hasLength(30));
    expect({for (final letter in letters) letter.cyrillic}, hasLength(30));
  });

  testWidgets('letters unknown in Russian come first, with hints', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HowToReadScreen());

    expect(find.textContaining('фонетическое'), findsOneWidget);
    for (final (latin, cyrillic, sound) in [
      ('č', 'ч', 'ч, твёрже русского'),
      ('ć', 'ћ', 'мягкое ч'),
      ('dž', 'џ', 'дж слитно, твёрдо'),
      ('đ', 'ђ', 'мягкое дж'),
      ('j', 'ј', 'й'),
      ('lj', 'љ', 'ль'),
      ('nj', 'њ', 'нь'),
    ]) {
      expect(find.text(latin), findsOneWidget, reason: latin);
      expect(find.text(cyrillic), findsWidgets, reason: cyrillic);
      expect(find.text(sound), findsOneWidget, reason: sound);
    }
    final tables = tester.widgetList<LetterTable>(find.byType(LetterTable));
    expect(tables.first.letters, SerbianLetter.notInRussian);
    expect(find.text('Буквы, которых нет в русском'), findsOneWidget);
  });

  testWidgets('the other letters sound as in Russian', (tester) async {
    await pumpScreen(tester, await testStore(), const HowToReadScreen());

    for (final latin in ['h', 'c']) {
      await tester.scrollUntilVisible(find.text(latin), 200);
      final row = find.ancestor(
        of: find.text(latin),
        matching: find.byType(Row),
      );
      final sound = latin == 'h' ? 'х' : 'ц';
      expect(
        find.descendant(of: row.first, matching: find.text(sound)),
        findsNWidgets(2),
        reason: 'Cyrillic letter and sound of $latin',
      );
    }
  });

  testWidgets('adjective declension is a placeholder', (tester) async {
    await pumpScreen(tester, await testStore(), const HowToReadScreen());

    await tester.scrollUntilVisible(find.text('Склонение прилагательных'), 400);

    expect(find.textContaining('появится вместе со словарём'), findsOneWidget);
  });

  testWidgets('no speak buttons without a Serbian voice', (tester) async {
    await pumpScreen(tester, await testStore(), const HowToReadScreen());

    expect(find.byIcon(Icons.volume_up), findsNothing);
  });

  testWidgets('a letter is spoken when a voice is installed', (tester) async {
    final speech = RecordingSpeech();
    await pumpScreen(
      tester,
      await testStore(),
      const HowToReadScreen(),
      speech: speech,
    );

    await tester.tap(find.byTooltip('Озвучить dž'));
    await tester.pump();

    expect(speech.spoken, ['dž']);
  });
}

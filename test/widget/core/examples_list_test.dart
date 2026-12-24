import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/examples_list.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/example.dart';

import 'pump_themed.dart';

final Color _primary = AppTheme.light.colorScheme.primary;

bool _highlighted(TextStyle style) => style.color == _primary;

/// Text of the highlighted part of the sentence [sentence].
String? _highlight(WidgetTester tester, String sentence) =>
    styledSpan(tester, sentence, _highlighted).text;

Future<void> _pumpList(
  WidgetTester tester,
  List<Example> examples, {
  String word = 'voda',
  ScriptMode script = ScriptMode.both,
  ValueChanged<Example>? onSpeak,
}) => pumpThemed(
  tester,
  ExamplesList(
    examples: examples,
    word: word,
    script: script,
    onSpeak: onSpeak,
  ),
);

void main() {
  group('ExamplesList', () {
    testWidgets('builds the speak button with the given builder', (
      tester,
    ) async {
      final spoken = <String>[];
      await pumpThemed(
        tester,
        ExamplesList(
          examples: const [Example(serbian: 'abc voda', russian: 'абв')],
          word: 'voda',
          onSpeak: (example) => spoken.add(example.serbian),
          speakButton: (example, onPressed) => SpeakButton(
            key: const Key('built'),
            onPressed: onPressed,
            preparing: true,
          ),
        ),
      );

      expect(find.byKey(const Key('built')), findsNothing);
      await tester.tap(find.text('abc voda', findRichText: true));
      await tester.pump();
      await tester.tap(find.byKey(const Key('built')));
      expect(spoken, ['abc voda']);
    });

    testWidgets('shows at most three examples', (tester) async {
      await _pumpList(tester, const [
        Example(serbian: 'aaa voda', russian: 'один'),
        Example(serbian: 'bbb voda', russian: 'два'),
        Example(serbian: 'ccc voda', russian: 'три'),
        Example(serbian: 'ddd voda', russian: 'четыре'),
      ]);

      expect(find.text('ccc voda'), findsOneWidget);
      expect(find.text('ddd voda'), findsNothing);
    });

    testWidgets('a tap on an example opens its translation', (tester) async {
      await _pumpList(tester, const [
        Example(serbian: 'aaa voda', russian: 'один'),
        Example(serbian: 'bbb voda', russian: 'два'),
      ]);
      expect(find.text('один'), findsNothing);
      expect(find.byIcon(Icons.expand_more), findsNWidgets(2));

      await tester.tap(find.text('aaa voda'));
      await tester.pump();

      expect(find.text('один'), findsOneWidget);
      expect(find.text('два'), findsNothing);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
    });

    testWidgets('highlights the word ignoring case and diacritics', (
      tester,
    ) async {
      await _pumpList(tester, const [
        Example(serbian: 'abc SCZ def', russian: 'перевод'),
      ], word: 'ščž');

      expect(_highlight(tester, 'abc SCZ def'), 'SCZ');
    });

    testWidgets('highlights an inflected form by its stem', (tester) async {
      await _pumpList(tester, const [
        Example(serbian: 'xx abce yy', russian: 'перевод'),
      ], word: 'abcd');

      expect(_highlight(tester, 'xx abce yy'), 'abce');
    });

    testWidgets('does not highlight the word inside another word', (
      tester,
    ) async {
      await _pumpList(tester, const [
        Example(serbian: 'napisati', russian: 'написать'),
      ], word: 'pisati');

      expect(tester.widget<Text>(find.text('napisati')).data, 'napisati');
    });

    testWidgets('shows sentences in Cyrillic when the script says so', (
      tester,
    ) async {
      await _pumpList(tester, const [
        Example(serbian: 'abc voda', russian: 'перевод'),
      ], script: ScriptMode.cyrillicOnly);

      expect(_highlight(tester, 'абц вода'), 'вода');
    });

    testWidgets('an open example speaks only with a callback', (tester) async {
      const example = Example(serbian: 'aaa voda', russian: 'один');
      await _pumpList(tester, const [example]);
      await tester.tap(find.text('aaa voda'));
      await tester.pump();
      expect(find.byType(IconButton), findsNothing);

      final spoken = <Example>[];
      await _pumpList(tester, const [example], onSpeak: spoken.add);
      await tester.tap(find.byType(SpeakButton));
      await tester.pump();

      expect(spoken, [example]);
      // The button speaks; the example stays open.
      expect(find.text('один'), findsOneWidget);
    });
  });
}

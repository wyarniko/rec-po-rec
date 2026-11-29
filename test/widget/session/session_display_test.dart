import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/forms_block.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import 'session_test_support.dart';

/// [voda] with a photo, an example and a forms table; the Serbian parts are
/// artificial.
final _full = Word(
  id: voda.id,
  serbian: voda.serbian,
  translation: voda.translation,
  frequencyRank: voda.frequencyRank,
  partOfSpeech: voda.partOfSpeech,
  gender: voda.gender,
  imageAsset: 'assets/images/voda.webp',
  examples: const [Example(serbian: 'abc voda', russian: 'абв вода')],
  forms: const [
    FormTable(
      title: 'Падежи',
      columns: ['ед. ч.'],
      rows: [
        FormRow(label: 'им.', values: ['voda']),
      ],
    ),
  ],
  categoryIds: voda.categoryIds,
);

void main() {
  group('Speech', () {
    testWidgets('speak buttons are hidden without a Serbian voice', (
      tester,
    ) async {
      await pumpSession(tester);

      expect(find.byType(SpeakButton), findsOneWidget);
      expect(find.byTooltip('Озвучить'), findsNothing);
    });

    testWidgets('a word is spoken on tap and at once when set', (tester) async {
      final speech = RecordingSpeech();
      await pumpSession(
        tester,
        speech: speech,
        settings: latinSettings.copyWith(autoSpeak: true),
      );
      expect(speech.spoken, ['voda']);

      await tester.tap(find.byTooltip('Озвучить'));
      await tester.pump();
      expect(speech.spoken, ['voda', 'voda']);
    });

    testWidgets('production speaks the word only once it is revealed', (
      tester,
    ) async {
      final speech = RecordingSpeech();
      await pumpSession(
        tester,
        speech: speech,
        words: const [voda],
        progress: [learning(voda)],
        settings: latinSettings.copyWith(autoSpeak: true),
      );
      expect(speech.spoken, isEmpty);

      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();
      expect(speech.spoken, ['voda']);
    });
  });

  group('Open card', () {
    testWidgets('shows the photo by the settings, examples and forms', (
      tester,
    ) async {
      await pumpSession(tester, words: [_full], progress: [learning(_full)]);
      // «Вместе с переводом»: production shows the photo at once.
      expect(find.byType(WordImage), findsOneWidget);
      expect(find.byType(FormsBlock), findsNothing);

      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      expect(find.byType(WordImage), findsOneWidget);
      expect(find.text('Показать перевод'), findsOneWidget);
      expect(find.text(FormsBlock.title), findsOneWidget);
      expect(find.text('Падежи'), findsNothing);
    });

    testWidgets('«никогда» hides the photo', (tester) async {
      await pumpSession(
        tester,
        words: [_full],
        progress: [learning(_full)],
        settings: latinSettings.copyWith(imageTiming: ImageTiming.never),
      );
      await tester.tap(find.text('Показать'));
      await tester.pumpAndSettle();

      expect(find.byType(WordImage), findsNothing);
    });

    testWidgets('selection keeps the photo for the open card', (tester) async {
      await pumpSession(tester, words: [_full]);
      expect(find.byType(WordImage), findsNothing);

      await tester.tap(find.text('Нажмите, чтобы открыть перевод'));
      await tester.pumpAndSettle();
      expect(find.byType(WordImage), findsOneWidget);
    });
  });
}

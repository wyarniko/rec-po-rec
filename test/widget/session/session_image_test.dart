import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';

import 'session_test_support.dart';

// «Когда показывать картинку» (`docs/product/dictionary.md`, «Картинка») on
// every phase and direction of the session.

const _photo = 'assets/images/words/voda.jpg';

/// [voda] with a photo.
final _withPhoto = Word(
  id: voda.id,
  serbian: voda.serbian,
  translation: voda.translation,
  frequencyRank: voda.frequencyRank,
  partOfSpeech: voda.partOfSpeech,
  gender: voda.gender,
  imageAsset: _photo,
  categoryIds: voda.categoryIds,
);

/// Settings that show the photo on the side with the Serbian word.
const Set<ImageTiming> _onSerbianSide = {
  ImageTiming.immediately,
  ImageTiming.withSerbian,
};

/// Settings that show the photo on the side with the translation.
const Set<ImageTiming> _onTranslationSide = {
  ImageTiming.immediately,
  ImageTiming.withTranslation,
};

final Finder _image = find.byWidgetPredicate(
  (widget) => widget is WordImage && widget.path == _photo,
);

/// Height of the photo on the card.
double _height(WidgetTester tester) => tester.widget<WordImage>(_image).height;

/// The width, in pixels, the photo is decoded at.
int? _decodedWidth(WidgetTester tester) {
  final image = tester.widget<Image>(
    find.descendant(of: _image, matching: find.byType(Image)),
  );

  return (image.image as ResizeImage).width;
}

/// A card of the photographed word in [direction].
CardProgress _card(
  Direction direction, {
  required LearningState state,
  DateTime? dueAt,
}) => CardProgress(
  key: CardKey(_withPhoto.id, direction),
  state: state,
  reviewNumber: state == LearningState.reviewing ? 2 : 0,
  interval: const Duration(minutes: 30),
  dueAt: dueAt,
  lastAnsweredAt: t0.subtract(const Duration(days: 1)),
);

/// How a session shows the photographed word.
typedef _Case = ({
  String name,
  SessionMode mode,
  AppSettings settings,
  List<CardProgress> progress,
  bool serbianShown,
  String reveal,
});

final List<_Case> _cases = [
  (
    name: 'selection in Serbian',
    mode: SessionMode.newWords,
    settings: latinSettings,
    progress: const [],
    serbianShown: true,
    reveal: 'Показать перевод',
  ),
  (
    name: 'selection in Russian',
    mode: SessionMode.newWords,
    settings: latinSettings.copyWith(
      selectionLanguage: SelectionLanguage.russian,
    ),
    progress: const [],
    serbianShown: false,
    reveal: 'Показать слово',
  ),
  (
    name: 'learning by production',
    mode: SessionMode.newWords,
    settings: latinSettings,
    progress: [_card(Direction.production, state: LearningState.learning)],
    serbianShown: false,
    reveal: 'Показать ответ',
  ),
  (
    name: 'learning by recognition',
    mode: SessionMode.newWords,
    settings: latinSettings.copyWith(
      learningDirection: DirectionMode.recognition,
    ),
    progress: [_card(Direction.recognition, state: LearningState.learning)],
    serbianShown: true,
    reveal: 'Показать ответ',
  ),
  (
    name: 'review by production',
    mode: SessionMode.review,
    settings: latinSettings,
    progress: [
      _card(
        Direction.production,
        state: LearningState.reviewing,
        dueAt: t0.subtract(const Duration(hours: 1)),
      ),
    ],
    serbianShown: false,
    reveal: 'Показать ответ',
  ),
  (
    name: 'review by recognition',
    mode: SessionMode.review,
    settings: latinSettings.copyWith(
      reviewDirection: DirectionMode.recognition,
    ),
    progress: [
      _card(
        Direction.recognition,
        state: LearningState.reviewing,
        dueAt: t0.subtract(const Duration(hours: 1)),
      ),
    ],
    serbianShown: true,
    reveal: 'Показать ответ',
  ),
];

void main() {
  for (final shown in _cases) {
    group('Photo on ${shown.name}', () {
      for (final timing in ImageTiming.values) {
        final onFront = shown.serbianShown
            ? _onSerbianSide.contains(timing)
            : _onTranslationSide.contains(timing);
        final onOpen = timing != ImageTiming.never;

        testWidgets(
          '«${timing.name}»: ${onFront ? 'on' : 'not on'} the first side, '
          '${onOpen ? 'on' : 'not on'} the open card',
          (tester) async {
            await pumpSession(
              tester,
              mode: shown.mode,
              words: [_withPhoto],
              progress: shown.progress,
              settings: shown.settings.copyWith(imageTiming: timing),
            );
            expect(find.text(shown.reveal), findsOneWidget);
            expect(_image, onFront ? findsOneWidget : findsNothing);

            await tester.tap(find.text(shown.reveal));
            await tester.pumpAndSettle();

            expect(find.text(shown.reveal), findsNothing);
            expect(_image, onOpen ? findsOneWidget : findsNothing);
          },
        );
      }
    });
  }

  group('Photo size', () {
    testWidgets('is large on the first side and as the cover of an answer', (
      tester,
    ) async {
      await pumpSession(
        tester,
        words: [_withPhoto],
        progress: [_card(Direction.production, state: LearningState.learning)],
      );
      final card = tester.getSize(find.byType(CardScrollBody)).width;
      expect(_height(tester), inInclusiveRange(160, 200));
      // As wide as the card inside its padding: decoded for that width on
      // a screen of 3 pixels per point.
      expect(
        _decodedWidth(tester),
        ((card - 2 * CardScrollBody.padding) * 3).round(),
      );

      await tester.tap(find.text('Выбрать'));
      await tester.pumpAndSettle();
      expect(_height(tester), inInclusiveRange(160, 200));

      await tester.tap(find.text('Написать'));
      await tester.pumpAndSettle();
      final cover = tester.getRect(_image);
      final sheet = tester.getRect(find.byType(CardSurface));
      expect(cover.topLeft, sheet.topLeft);
      expect(cover.width, sheet.width);
      expect(cover.height, greaterThan(160));
    });

    testWidgets('is large on the open card', (tester) async {
      await pumpSession(
        tester,
        words: [_withPhoto],
        progress: [_card(Direction.production, state: LearningState.learning)],
      );
      await tester.tap(find.text('Показать ответ'));
      await tester.pumpAndSettle();

      expect(_height(tester), inInclusiveRange(180, 200));
    });

    testWidgets('is large on the open selection card', (tester) async {
      await pumpSession(tester, words: [_withPhoto]);
      await tester.tap(find.text('Показать перевод'));
      await tester.pumpAndSettle();

      expect(_height(tester), inInclusiveRange(180, 200));
    });
  });
}

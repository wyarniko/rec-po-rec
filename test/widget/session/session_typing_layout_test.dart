import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/last_action_bar.dart';

import 'session_test_support.dart';

// While the answer is typed, the whole card is above the keyboard: nothing
// to scroll, and the photo in view (`docs/product/learning.md`,
// «Заучивание»).

/// A screen with the keyboard up, in logical pixels.
typedef _Screen = ({String name, Size size, double keyboard, double textScale});

const List<_Screen> _screens = [
  (name: 'a phone', size: Size(384, 832), keyboard: 283, textScale: 1),
  (name: 'large text', size: Size(384, 832), keyboard: 283, textScale: 1.3),
  (name: 'a small phone', size: Size(360, 680), keyboard: 250, textScale: 1),
];

const double _statusBar = 36;

const _photo = 'assets/images/words/voda.jpg';

Word _word({String translation = 'вода', String? image}) => Word(
  id: voda.id,
  serbian: voda.serbian,
  translation: translation,
  frequencyRank: voda.frequencyRank,
  partOfSpeech: voda.partOfSpeech,
  gender: voda.gender,
  imageAsset: image,
  categoryIds: voda.categoryIds,
);

final Map<String, Word> _words = {
  'a photo': _word(image: _photo),
  'no photo': _word(),
  'a photo and a long translation': _word(
    translation: 'поприветствовать, передать привет',
    image: _photo,
  ),
  'a long translation': _word(
    translation: 'зарегистрировать, заявить, сообщить',
  ),
};

/// Every button of the screen while typing.
List<Finder> get _buttons => [
  find.byTooltip('Закончить занятие'),
  find.byTooltip('Отменить последнюю оценку'),
  find.byTooltip('Ещё действия'),
  find.byTooltip('Проверить'),
  find.widgetWithText(TextButton, 'Подсказка'),
  find.widgetWithText(TextButton, 'Выбрать'),
  find.widgetWithText(TextButton, 'Показать'),
  for (final letter in ['š', 'đ', 'č', 'ć', 'ž']) find.text(letter),
];

void _raiseKeyboard(WidgetTester tester, _Screen screen) {
  const ratio = 3.0;
  tester.view
    ..physicalSize = screen.size * ratio
    ..devicePixelRatio = ratio
    ..padding = const FakeViewPadding(top: _statusBar * ratio)
    ..viewInsets = FakeViewPadding(bottom: screen.keyboard * ratio);
  tester.platformDispatcher.textScaleFactorTestValue = screen.textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void _expectAllInView(WidgetTester tester, _Screen screen) {
  final bottom = screen.size.height - screen.keyboard;
  final area = Rect.fromLTRB(0, _statusBar, screen.size.width, bottom);
  for (final finder in [..._buttons, find.byType(TextField)]) {
    final rect = tester.getRect(finder);
    expect(area.expandToInclude(rect), area, reason: '$finder');
    expect(finder.hitTestable(), findsOneWidget, reason: '$finder');
  }
}

/// How far the card can be scrolled.
double _scrollExtent(WidgetTester tester) => tester
    .state<ScrollableState>(
      find
          .ancestor(
            of: find.byType(TextField),
            matching: find.byType(Scrollable),
          )
          .first,
    )
    .position
    .maxScrollExtent;

/// The fonts of the app: the test font is much wider.
Future<void> _loadFonts() => Future.wait([
  for (final family in const ['Onest', 'Lora'])
    (FontLoader(
      family,
    )..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load(),
]);

void main() {
  setUpAll(_loadFonts);

  for (final screen in _screens) {
    group('Typing on ${screen.name}', () {
      for (final MapEntry(key: name, value: word) in _words.entries) {
        testWidgets('$name: all is above the keyboard', (tester) async {
          await pumpSession(
            tester,
            words: [word],
            progress: [learning(word)],
            settings: latinSettings.copyWith(answerMode: AnswerMode.typing),
          );
          _raiseKeyboard(tester, screen);
          await tester.pumpAndSettle();

          _expectAllInView(tester, screen);
          expect(_scrollExtent(tester), 0);
          if (word.imageAsset != null) {
            expect(
              tester.getSize(find.byType(WordImage)).height,
              greaterThan(screen.name == 'a small phone' ? 60 : 160),
            );
          }

          await typeAnswer(tester, 'abc');
          expect(find.text('Неверно — попробуйте ещё раз'), findsOneWidget);
          _expectAllInView(tester, screen);
          expect(_scrollExtent(tester), 0);
        });
      }
    });
  }

  testWidgets('a screen too low for the answer scrolls', (tester) async {
    await pumpSession(
      tester,
      progress: [learning(voda), learning(ruka)],
      settings: latinSettings.copyWith(answerMode: AnswerMode.typing),
    );
    _raiseKeyboard(tester, (
      name: 'low',
      size: const Size(700, 440),
      keyboard: 160,
      textScale: 1,
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(_scrollExtent(tester), greaterThan(0));
  });

  testWidgets('the last action gives its room to the card, undo stays', (
    tester,
  ) async {
    await pumpSession(tester, progress: [learning(voda), learning(ruka)]);
    await showAnswer(tester);
    await grade(tester, 'Запомнил');
    expect(find.byType(LastActionBar), findsOneWidget);

    await tester.tap(find.text('Написать'));
    await tester.pumpAndSettle();
    expect(find.byType(LastActionBar), findsNothing);

    await tester.tap(find.byTooltip('Отменить последнюю оценку'));
    await tester.pumpAndSettle();
    expect(find.text('Перевод: вода'), findsOneWidget);
  });

  testWidgets('other ways to answer are beside the hint', (tester) async {
    await pumpSession(tester, progress: [learning(voda), learning(ruka)]);
    await tester.tap(find.text('Написать'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(TextButton, 'Выбрать'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Любой выбор откроет карточку'), findsOneWidget);

    await tester.tap(find.text('Написать'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Показать'));
    await tester.pumpAndSettle();
    expect(find.text('Перевод: вода'), findsOneWidget);
  });

  testWidgets('opening the field does not speak the word again', (
    tester,
  ) async {
    final speech = RecordingSpeech();
    await pumpSession(
      tester,
      mode: SessionMode.review,
      words: const [voda],
      progress: [
        CardProgress(
          key: CardKey(voda.id, Direction.recognition),
          state: LearningState.reviewing,
          reviewNumber: 2,
          interval: const Duration(minutes: 30),
          dueAt: t0.subtract(const Duration(hours: 1)),
        ),
      ],
      settings: latinSettings.copyWith(
        reviewDirection: DirectionMode.recognition,
        autoSpeak: true,
      ),
      speech: speech,
    );
    expect(speech.spoken, ['voda']);

    await tester.tap(find.text('Написать'));
    await tester.pumpAndSettle();
    expect(find.text('Напишите перевод'), findsOneWidget);
    expect(speech.spoken, ['voda']);

    await tester.tap(find.byTooltip('Озвучить'));
    await tester.pump();
    expect(speech.spoken, ['voda', 'voda']);
  });
}

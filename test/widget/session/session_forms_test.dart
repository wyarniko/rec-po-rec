import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/form_sentence_text.dart';

import 'session_test_support.dart';

/// A verb with the forms quoted in ADR 0004; other cells are made up.
const _biti = Word(
  id: 'biti',
  serbian: 'biti',
  translation: 'быть',
  frequencyRank: 9,
  partOfSpeech: PartOfSpeech.verb,
  categoryIds: ['first-words'],
  forms: [
    FormTable(
      title: 'Настоящее время',
      columns: ['ед. ч.', 'мн. ч.'],
      rows: [
        FormRow(label: '1-е лицо', values: ['jesam, sam', 'smo']),
        FormRow(label: '2-е лицо', values: ['si', 'abc, si']),
        FormRow(label: '3-е лицо', values: ['je', 'abd']),
      ],
    ),
  ],
);

FormSentence _sentence(
  String form,
  String serbian,
  List<(int, int)> cells, {
  String russian = 'перевод',
}) => FormSentence(
  form: form,
  cells: [
    for (final (row, column) in cells)
      FormCell(table: 0, row: row, column: column),
  ],
  serbian: serbian,
  russian: russian,
);

final FormSentence _gladanSam = _sentence('sam', 'Gladan sam.', [
  (0, 0),
], russian: 'Я голоден.');

/// The word card of [_biti] held for five days: its forms are open.
final _held = CardProgress(
  key: const CardKey('biti', Direction.production),
  state: LearningState.reviewing,
  reviewNumber: 4,
  interval: const Duration(days: 5),
  dueAt: t0.add(const Duration(days: 5)),
  lastAnsweredAt: t0,
);

const _formsOn = AppSettings(
  script: ScriptMode.latinOnly,
  selectedCategoryIds: {'first-words'},
  onboardingCompleted: true,
  gestureHintShown: true,
  formDrills: true,
);

/// A session whose only card is the form card of [sentences]' first form.
Future<AppStore> _pumpForms(
  WidgetTester tester, {
  List<FormSentence>? sentences,
  AppSettings settings = _formsOn,
}) => pumpSession(
  tester,
  words: const [_biti],
  settings: settings,
  progress: [_held],
  formSentences: {
    'biti': sentences ?? [_gladanSam],
  },
);

Finder _rich(String text) => find.text(text, findRichText: true);

Future<void> _tapMode(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a form card shows the gap, the translation and the word', (
    tester,
  ) async {
    await _pumpForms(tester);

    expect(find.text('ВСТАВЬТЕ ФОРМУ'), findsOneWidget);
    expect(_rich('Gladan ${FormSentenceText.gapLabel}.'), findsOneWidget);
    expect(find.text('Я голоден.'), findsOneWidget);
    expect(_rich('Слово: biti — быть'), findsOneWidget);
    expect(find.text('sam'), findsNothing);
  });

  testWidgets('the typed form opens the card with the explanation', (
    tester,
  ) async {
    await _pumpForms(tester);
    await _tapMode(tester, 'Написать');

    await typeAnswer(tester, 'sam');

    expect(find.text('Верно'), findsOneWidget);
    expect(_rich('Gladan sam.'), findsOneWidget);
    expect(
      _rich('sam — настоящее время, 1-е лицо, ед. ч. от biti'),
      findsOneWidget,
    );
    expect(find.text('Также: jesam'), findsOneWidget);
  });

  testWidgets('the sentence stays in view while the form is typed', (
    tester,
  ) async {
    await _pumpForms(tester);
    await _tapMode(tester, 'Написать');
    tester.view.viewInsets = const FakeViewPadding(bottom: 283 * 3);
    await tester.pumpAndSettle();

    expect(find.text('Вставьте форму'), findsOneWidget);
    for (final finder in [
      _rich('Gladan ${FormSentenceText.gapLabel}.'),
      find.text('Я голоден.'),
      find.byTooltip('Проверить'),
      find.text('Подсказка'),
      find.text('Показать'),
    ]) {
      expect(finder.hitTestable(), findsOneWidget, reason: '$finder');
    }
  });

  testWidgets('another spelling of the cell is right too', (tester) async {
    await _pumpForms(tester);
    await _tapMode(tester, 'Написать');

    await typeAnswer(tester, 'jesam');

    expect(find.text('Верно'), findsOneWidget);
  });

  testWidgets('a wrong form is marked and advises «показать ещё»', (
    tester,
  ) async {
    await _pumpForms(tester);
    await _tapMode(tester, 'Написать');

    for (var attempt = 0; attempt < 3; attempt++) {
      await typeAnswer(tester, 'si');
    }

    expect(find.textContaining('Неверно'), findsOneWidget);
    expect(gradeButton('Показать ещё'), findsOneWidget);
  });

  testWidgets('choices are other forms of the word', (tester) async {
    await _pumpForms(tester);

    await _tapMode(tester, 'Выбрать');

    final options = find.descendant(
      of: find.byType(OutlinedButton),
      matching: find.byType(Text),
    );
    final texts = [
      for (final text in tester.widgetList<Text>(options)) text.data,
    ];
    expect(texts, hasLength(4));
    expect(texts, contains('sam'));
    expect(texts, isNot(contains('jesam')));

    await tester.tap(find.text('sam'));
    await tester.pumpAndSettle();
    expect(find.text('Верно'), findsOneWidget);
    expect(find.text('Вы выбрали: '), findsOneWidget);
  });

  testWidgets('a sentence that fits two cells names both', (tester) async {
    await _pumpForms(
      tester,
      sentences: [
        _sentence('si', 'Abc si.', [(1, 0), (1, 1)]),
      ],
    );

    await showAnswer(tester);

    expect(
      _rich(
        'si — настоящее время, 2-е лицо, ед. ч.; '
        'настоящее время, 2-е лицо, мн. ч. от biti',
      ),
      findsOneWidget,
    );
    expect(find.text('Также: abc'), findsOneWidget);
  });

  testWidgets('the card follows the Cyrillic script', (tester) async {
    await _pumpForms(
      tester,
      settings: _formsOn.copyWith(script: ScriptMode.cyrillicOnly),
    );

    expect(_rich('Гладан ${FormSentenceText.gapLabel}.'), findsOneWidget);
    expect(_rich('Слово: бити — быть'), findsOneWidget);

    await _tapMode(tester, 'Выбрать');
    expect(find.text('сам'), findsOneWidget);
    await tester.tap(find.text('сам'));
    await tester.pumpAndSettle();

    expect(_rich('Гладан сам.'), findsOneWidget);
    expect(
      _rich('сам — настоящее время, 1-е лицо, ед. ч. от бити'),
      findsOneWidget,
    );
  });

  testWidgets('«запомнил» saves the form, not the word or the goal', (
    tester,
  ) async {
    final store = await _pumpForms(tester);
    await showAnswer(tester);

    await swipe(tester, SwipeSide.left);

    final form = store.formProgress[const CardKey.form('biti', 'sam')];
    expect(form?.state, LearningState.reviewing);
    expect(store.cardOf(_held.key), _held);
    expect(store.dailyProgress().memorized, 0);
  });

  testWidgets('a form card comes back on review with its sentence', (
    tester,
  ) async {
    await pumpSession(
      tester,
      mode: SessionMode.review,
      words: const [_biti],
      settings: _formsOn,
      progress: [
        _held,
        CardProgress(
          key: const CardKey.form('biti', 'sam'),
          state: LearningState.reviewing,
          reviewNumber: 1,
          interval: const Duration(minutes: 30),
          dueAt: t0.subtract(const Duration(minutes: 1)),
          lastAnsweredAt: t0.subtract(const Duration(minutes: 31)),
        ),
      ],
      formSentences: {
        'biti': [_gladanSam],
      },
    );

    expect(find.text('Повторение'), findsOneWidget);
    expect(_rich('Gladan ${FormSentenceText.gapLabel}.'), findsOneWidget);
    expect(gradeButton('Вспомнил'), findsOneWidget);
  });

  testWidgets('a long sentence keeps its gap in view on a narrow screen', (
    tester,
  ) async {
    await _pumpForms(
      tester,
      sentences: [
        _sentence(
          'sam',
          'Abc abc abc abc abc abc abc abc abc abc abc abc sam abc abc.',
          [(0, 0)],
        ),
      ],
    );
    tester.view.physicalSize = const Size(960, 1700);
    await tester.pumpAndSettle();

    final gap = find.textContaining(
      FormSentenceText.gapLabel,
      findRichText: true,
    );
    expect(gap, findsOneWidget);
    expect(tester.getRect(gap).right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });
}

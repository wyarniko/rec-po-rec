import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/settings/lesson_settings_screen.dart';
import 'package:rec_po_rec/features/stats/stats_screen.dart';

import '../shell/shell_test_support.dart';

// Serbian text in tests: only words from the docs and artificial strings
// (AGENTS.md).

/// A word with two forms and a sentence for each; its card is held five
/// days, so the forms are open.
const _biti = Word(
  id: 'biti',
  serbian: 'biti',
  translation: 'быть',
  frequencyRank: 9,
  categoryIds: ['first-words'],
  forms: [
    FormTable(
      title: 'Настоящее время',
      columns: ['ед. ч.'],
      rows: [
        FormRow(label: '1-е лицо', values: ['sam']),
        FormRow(label: '2-е лицо', values: ['si']),
      ],
    ),
  ],
);

FormSentence _sentence(String form, int row) => FormSentence(
  form: form,
  cells: [FormCell(table: 0, row: row, column: 0)],
  serbian: 'Abc $form.',
  russian: 'перевод',
);

const _formsOn = AppSettings(
  onboardingCompleted: true,
  selectedCategoryIds: {'first-words'},
  formDrills: true,
);

Future<AppStore> _store({
  AppSettings settings = _formsOn,
  List<CardProgress> forms = const [],
}) => testStore(
  settings: settings,
  words: const [_biti],
  formSentences: {
    'biti': [_sentence('sam', 0), _sentence('si', 1)],
  },
  progress: [
    CardProgress(
      key: const CardKey('biti', Direction.production),
      state: LearningState.reviewing,
      reviewNumber: 4,
      interval: const Duration(days: 5),
      dueAt: testNow.add(const Duration(days: 5)),
      lastAnsweredAt: testNow.subtract(const Duration(days: 1)),
    ),
    ...forms,
  ],
);

/// The form card of [form] on review, due at [dueAt].
CardProgress _reviewing(String form, DateTime dueAt) => CardProgress(
  key: CardKey.form('biti', form),
  state: LearningState.reviewing,
  reviewNumber: 1,
  interval: const Duration(minutes: 30),
  dueAt: dueAt,
);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Home', () {
    testWidgets('offers a session for the forms alone', (tester) async {
      final store = await _store();
      await pumpScreen(tester, store, const HomeScreen());

      expect(find.text('2 формы'), findsOneWidget);
      expect(find.text('Начать занятие'), findsOneWidget);
      expect(find.text('Формы: 0 на повторении'), findsOneWidget);
      expect(find.text('Сегодня формы не ждут'), findsOneWidget);
    });

    testWidgets('counts forms on review and due today', (tester) async {
      final store = await _store(
        forms: [
          _reviewing('sam', testNow.subtract(const Duration(minutes: 5))),
          _reviewing('si', testNow.add(const Duration(days: 2))),
        ],
      );
      await pumpScreen(tester, store, const HomeScreen());

      expect(find.text('Формы: 2 на повторении'), findsOneWidget);
      expect(find.text('Сегодня ждёт 1 форма'), findsOneWidget);
      expect(find.text('1 форма'), findsOneWidget);
    });

    testWidgets('shows no forms while the drills are off', (tester) async {
      final store = await _store(
        settings: _formsOn.copyWith(formDrills: false),
      );
      await pumpScreen(tester, store, const HomeScreen());

      expect(find.textContaining('Формы'), findsNothing);
      expect(find.text('Начать занятие'), findsNothing);
    });
  });

  group('Statistics', () {
    testWidgets('has a card of forms while the drills are on', (tester) async {
      final store = await _store(
        forms: [_reviewing('sam', testNow.add(const Duration(hours: 2)))],
      );
      await pumpScreen(tester, store, const StatsScreen());
      await tester.scrollUntilVisible(
        find.text('Формы'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('1 форма на повторении'), findsOneWidget);
      expect(find.text('сегодня ждут: 1'), findsOneWidget);
    });

    testWidgets('has none until a form is on review', (tester) async {
      await pumpScreen(tester, await _store(), const StatsScreen());

      expect(find.text('Формы'), findsNothing);
    });

    testWidgets('has none while they are off', (tester) async {
      final store = await _store(
        settings: _formsOn.copyWith(formDrills: false),
      );
      await pumpScreen(tester, store, const StatsScreen());

      expect(find.text('Формы'), findsNothing);
    });
  });

  group('Settings', () {
    testWidgets('the drills switch on and take a daily limit', (tester) async {
      final store = await testStore();
      await pumpScreen(tester, store, const LessonSettingsScreen());
      SegmentedButton<int> limit() => tester.widget(
        find.ancestor(
          of: find.text('3'),
          matching: find.byType(SegmentedButton<int>),
        ),
      );
      await tester.scrollUntilVisible(find.text('Новых форм в день'), 200);
      await tester.pumpAndSettle();
      // The limit is in view all the time, but works only with the drills.
      expect(limit().onSelectionChanged, isNull);

      await _tapVisible(tester, find.text('Тренировать формы'));
      expect(store.settings.formDrills, isTrue);
      await _tapVisible(tester, find.text('10'));

      final saved = await store.services.settings.load();
      expect(saved.formDrills, isTrue);
      expect(saved.newFormsPerDay, 10);
      expect(limit().selected, {10});
    });
  });

  testWidgets('«Как это работает» explains the form drills', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const HowItWorksScreen());

    await tester.scrollUntilVisible(
      find.text('Тренировка форм'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('дошла до 5 дней'), findsOneWidget);
    expect(find.textContaining('не больше, чем 5 новых форм'), findsOneWidget);
  });
}

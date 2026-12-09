import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_setup_screen.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';

import '../shell/shell_test_support.dart';

final DateTime _today = testNow.subtract(const Duration(hours: 1));

/// voda is due, ruka comes back at 13:00, slovo is due outside the
/// selected categories, ruka was memorized today and the last three days
/// had practice. dobar-dan is the one new word left.
Future<AppStore> _busyStore() {
  return testStore(
    progress: [
      card('voda', LearningState.reviewing, dueAt: _today),
      card(
        'ruka',
        LearningState.reviewing,
        dueAt: testNow.add(const Duration(hours: 3)),
      ),
      card('slovo', LearningState.reviewing, dueAt: _today),
    ],
    log: [
      answer('voda', _today.subtract(const Duration(days: 2))),
      answer('voda', _today.subtract(const Duration(days: 1))),
      answer('ruka', _today, memorized: true),
    ],
  );
}

/// The goal of one word is met by ruka, which comes back at 13:00; nothing
/// is due. With [categories] none, no new words are left either.
Future<AppStore> _doneStore({Set<String>? categories}) {
  return testStore(
    settings: AppSettings(
      onboardingCompleted: true,
      dailyGoal: 1,
      selectedCategoryIds: categories ?? AppSettings.defaultCategoryIds,
    ),
    progress: [
      card(
        'ruka',
        LearningState.reviewing,
        dueAt: testNow.add(const Duration(hours: 3)),
      ),
    ],
    log: [answer('ruka', _today, memorized: true)],
  );
}

/// Only a selection answer yesterday: not the first day, nothing to review.
final List<AnswerLogEntry> _selectedYesterday = [
  answer(
    'stolica',
    testNow.subtract(const Duration(days: 1)),
    phase: LearningPhase.selection,
  ),
];

Finder _rich(String text) => find.text(text, findRichText: true);

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
}

SessionMode _openedMode(WidgetTester tester) =>
    tester.widget<SessionScreen>(find.byType(SessionScreen)).mode;

void main() {
  group('first day', () {
    testWidgets('explains the three steps and offers the first words', (
      tester,
    ) async {
      await pumpScreen(tester, await testStore(), const HomeScreen());

      expect(find.text('КАК ЭТО РАБОТАЕТ'), findsOneWidget);
      expect(find.text('Три шага для каждого слова'), findsOneWidget);
      for (final step in ['Отбор', 'Заучивание', 'Повторение']) {
        expect(find.text(step), findsOneWidget, reason: step);
      }
      expect(find.textContaining('10 слов за раз'), findsOneWidget);
      expect(find.textContaining('дойдёт до 60 дней'), findsOneWidget);
      expect(
        find.text('Цель дня — 10 новых слов. Можно поменять в настройках.'),
        findsOneWidget,
      );
      expect(find.text('Учу из категорий · 3 слова'), findsOneWidget);
      // No streak, review or second launch button yet.
      expect(find.textContaining('Серия'), findsNothing);
      expect(find.text('Начать занятие'), findsNothing);
      expect(find.byType(FilledButton), findsOneWidget);

      await _tapVisible(tester, find.text('Отобрать первые 3 слова'));
      expect(_openedMode(tester), SessionMode.newWords);
    });

    testWidgets('links «Как читать» and «Как это работает»', (tester) async {
      await pumpScreen(tester, await testStore(), const HomeScreen());

      expect(find.text('30 букв, 9 из них нет в русском'), findsOneWidget);
      await _tapVisible(tester, find.text('Как читать по-сербски'));
      expect(find.byType(HowToReadScreen), findsOneWidget);
      await _back(tester);

      await _tapVisible(tester, find.text('Подробнее о занятиях'));
      expect(find.byType(HowItWorksScreen), findsOneWidget);
    });

    testWidgets('without new words leads to the categories', (tester) async {
      var opened = 0;
      await pumpScreen(
        tester,
        await testStore(
          settings: const AppSettings(
            onboardingCompleted: true,
            selectedCategoryIds: {},
          ),
        ),
        HomeScreen(onChangeCategories: () => opened += 1),
      );

      expect(find.textContaining('Отобрать'), findsNothing);
      expect(find.text('Категории не выбраны'), findsOneWidget);
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Выбрать категории'),
      );
      expect(opened, 1);
      expect(find.byType(SessionScreen), findsNothing);
    });
  });

  group('an ordinary day', () {
    testWidgets('names the plan and the daily goal', (tester) async {
      await pumpScreen(tester, await _busyStore(), const HomeScreen());

      expect(find.text('СЕГОДНЯ'), findsOneWidget);
      expect(find.text('1 слово на повторение, затем 1 новое'), findsOneWidget);
      expect(_rich('Цель дня: 1 из 10 новых слов'), findsOneWidget);
      expect(find.text('осталось 9'), findsOneWidget);
      expect(find.text('Смешанный режим'), findsNothing);
    });

    testWidgets('one filled button starts the mixed session', (tester) async {
      await pumpScreen(tester, await _busyStore(), const HomeScreen());

      expect(find.byType(FilledButton), findsOneWidget);
      await _tapVisible(tester, find.text('Начать занятие'));
      expect(_openedMode(tester), SessionMode.mixed);
      await _back(tester);

      await _tapVisible(tester, find.text('Только повторение · 1'));
      expect(_openedMode(tester), SessionMode.review);
      await _back(tester);

      await _tapVisible(tester, find.text('Только новые'));
      expect(_openedMode(tester), SessionMode.newWords);
    });

    testWidgets('shows the streak and the next wave of review', (tester) async {
      await pumpScreen(tester, await _busyStore(), const HomeScreen());

      expect(find.text('Серия: 3 дня'), findsOneWidget);
      expect(find.text('Сегодня засчитан · рекорд — 3 дня'), findsOneWidget);
      expect(find.text('Ещё 1 слово — через 3 часа'), findsOneWidget);
      expect(find.text('около 13:00 придёт на повторение'), findsOneWidget);
    });

    testWidgets('with only new words offers no «Только …» buttons', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        await testStore(log: _selectedYesterday),
        const HomeScreen(),
      );

      expect(find.text('3 новых слова'), findsOneWidget);
      expect(find.text('Начать занятие'), findsOneWidget);
      expect(find.textContaining('Только'), findsNothing);
      expect(find.text('Серия: 0 дней'), findsOneWidget);
      expect(find.text('Начните сегодня'), findsOneWidget);
    });

    testWidgets('words still being memorized come before new ones', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        await testStore(progress: [card('voda', LearningState.learning)]),
        const HomeScreen(),
      );

      expect(find.text('1 слово на заучивание, затем 2 новых'), findsOneWidget);
    });

    testWidgets('the categories line opens «Словарь»; «Пролистать» opens', (
      tester,
    ) async {
      var opened = 0;
      await pumpScreen(
        tester,
        await _busyStore(),
        HomeScreen(onChangeCategories: () => opened += 1),
      );

      expect(find.text('Учу из категорий · 1 новое'), findsOneWidget);
      expect(
        find.text('Первые слова, Приветствия и вежливость'),
        findsOneWidget,
      );
      await _tapVisible(tester, find.text('Учу из категорий · 1 новое'));
      expect(opened, 1);

      await _tapVisible(tester, find.text('Пролистать карточки'));
      expect(find.byType(BrowseSetupScreen), findsOneWidget);
    });

    testWidgets('«Как читать» has a label and opens the letters', (
      tester,
    ) async {
      await pumpScreen(tester, await _busyStore(), const HomeScreen());

      await _tapVisible(tester, find.widgetWithText(TextButton, 'Как читать'));

      expect(find.byType(HowToReadScreen), findsOneWidget);
    });
  });

  group('all done', () {
    testWidgets('says so and when the next words come', (tester) async {
      await pumpScreen(tester, await _doneStore(), const HomeScreen());

      expect(find.text('На сегодня всё'), findsOneWidget);
      expect(find.text('Цель выполнена, повторять нечего'), findsOneWidget);
      expect(_rich('Цель дня: 1 из 1 нового слова'), findsOneWidget);
      expect(find.text('выполнено'), findsOneWidget);
      expect(
        _rich('1 слово придёт на повторение через 3 часа — около 13:00.'),
        findsOneWidget,
      );
      // The tonal «Ещё …» is the only button: nothing to start a session on.
      expect(find.text('Начать занятие'), findsNothing);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Ещё 2 новых слова'), findsOne);
    });

    testWidgets('«Ещё 2 новых слова» raises the goal and opens new words', (
      tester,
    ) async {
      final store = await _doneStore();
      await pumpScreen(tester, store, const HomeScreen());

      await _tapVisible(tester, find.text('Ещё 2 новых слова'));

      expect(_openedMode(tester), SessionMode.newWords);
      expect(store.dailyProgress().target, 6);
    });

    testWidgets('without new words leads to the categories', (tester) async {
      var opened = 0;
      await pumpScreen(
        tester,
        await _doneStore(categories: const {}),
        HomeScreen(onChangeCategories: () => opened += 1),
      );

      expect(find.textContaining('Ещё'), findsNothing);
      await _tapVisible(
        tester,
        find.widgetWithText(FilledButton, 'Выбрать категории'),
      );
      expect(opened, 1);
      expect(find.byType(SessionScreen), findsNothing);
    });

    testWidgets('a goal not met but nothing left says why', (tester) async {
      await pumpScreen(
        tester,
        await testStore(
          settings: const AppSettings(
            onboardingCompleted: true,
            selectedCategoryIds: {'greetings'},
          ),
          progress: [card('dobar-dan', LearningState.familiar)],
          log: _selectedYesterday,
        ),
        const HomeScreen(),
      );

      expect(find.text('На сегодня всё'), findsOneWidget);
      expect(
        find.text('Повторять нечего, новых слов в выбранных категориях нет'),
        findsOneWidget,
      );
      expect(find.text('Начать занятие'), findsNothing);
    });
  });
}

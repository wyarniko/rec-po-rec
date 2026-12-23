import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/settings/settings_screen.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';

import '../shell/shell_test_support.dart';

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

/// Opens the page [title] of the second level.
Future<void> _openPage(WidgetTester tester, String title) async {
  await _tapVisible(tester, find.text(title));
  expect(find.widgetWithText(AppBar, title), findsOneWidget);
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

/// Settings as stored, not only in memory.
Future<AppSettings> _saved(AppStore store) => store.services.settings.load();

void main() {
  testWidgets('switches are saved', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

    await _tapVisible(tester, find.text('Озвучивать сразу'));
    await _openPage(tester, 'Занятие');
    await _tapVisible(tester, find.text('Строгая проверка'));
    await _tapVisible(tester, find.text('Повторять из всех категорий'));
    await _back(tester);
    await _openPage(tester, 'Карточка');
    await _tapVisible(tester, find.text('Показывать ударение'));

    for (final settings in [store.settings, await _saved(store)]) {
      expect(settings.showStress, isFalse);
      expect(settings.strictCheck, isTrue);
      expect(settings.reviewAllCategories, isTrue);
      expect(settings.autoSpeak, isTrue);
    }
  });

  testWidgets('«Куда смахивать «Знаю»» picks the side of swipes', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());
    await _openPage(tester, 'Занятие');

    await tester.scrollUntilVisible(find.text('Куда смахивать «Знаю»'), 200);
    expect(
      find.text('Кнопки под карточкой встанут на ту же сторону'),
      findsOneWidget,
    );
    final buttons = find.byType(SegmentedButton<bool>);
    expect(tester.widget<SegmentedButton<bool>>(buttons).selected, {false});

    await _tapVisible(tester, find.text('Вправо'));
    expect(store.settings.invertSwipes, isTrue);
    expect((await _saved(store)).invertSwipes, isTrue);
    expect(tester.widget<SegmentedButton<bool>>(buttons).selected, {true});

    await _tapVisible(tester, find.text('Влево'));
    expect((await _saved(store)).invertSwipes, isFalse);
  });

  testWidgets('plain names keep the same settings', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());
    await _openPage(tester, 'Занятие');

    expect(
      find.text('Видите перевод — вспоминаете сербское слово'),
      findsNWidgets(2),
    );
    await _tapVisible(tester, find.text('Что вспоминать при заучивании'));
    await tester.tap(find.text('Видите сербское слово — вспоминаете перевод'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Что вспоминать на повторении'));
    await tester.tap(find.text('И то и другое'));
    await tester.pumpAndSettle();
    expect(
      find.text('Когда пауза между повторениями дошла до 60 дней'),
      findsOneWidget,
    );
    await _tapVisible(tester, find.text('Когда слово освоено'));
    await tester.tap(find.text('90 дней'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Как показывать новые слова'));
    await tester.tap(find.text('По-русски'));
    await tester.pumpAndSettle();

    final saved = await _saved(store);
    expect(saved.learningDirection, DirectionMode.recognition);
    expect(saved.reviewDirection, DirectionMode.both);
    expect(saved.masteryThresholdDays, 90);
    expect(saved.selectionLanguage, SelectionLanguage.russian);
    expect(
      find.text('Когда пауза между повторениями дошла до 90 дней'),
      findsOneWidget,
    );
    for (final jargon in [
      'Направление',
      'Воспроизведение',
      'Порог',
      'Инверт',
    ]) {
      expect(find.textContaining(jargon), findsNothing, reason: jargon);
    }
  });

  testWidgets('the first level is short: names without explanations', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      await testStore(),
      const SettingsScreen(),
      speech: RecordingSpeech(),
    );

    final rows = tester.widgetList<ListTile>(find.byType(ListTile));
    expect([for (final row in rows) row.subtitle].nonNulls, isEmpty);
    expect(find.text('Сербского нет'), findsNothing);
    for (final deeper in [
      'Когда слово освоено',
      'Строгая проверка',
      'Скорость',
      'Сбросить весь прогресс',
    ]) {
      expect(find.text(deeper), findsNothing, reason: deeper);
    }
  });

  testWidgets('a value picked from a list is saved and shown', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

    await _tapVisible(tester, find.text('Цель дня'));
    await tester.tap(find.text('15 новых слов'));
    await tester.pumpAndSettle();
    expect(find.text('15 слов'), findsOneWidget);
    await _tapVisible(tester, find.text('Письмо'));
    await tester.tap(find.text('Только латиница'));
    await tester.pumpAndSettle();

    final saved = await _saved(store);
    expect(saved.script, ScriptMode.latinOnly);
    expect(saved.dailyGoal, 15);
    expect(find.text('Латиница'), findsOneWidget);
  });

  testWidgets('a dismissed choice changes nothing', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());
    await _openPage(tester, 'Карточка');

    await _tapVisible(tester, find.text('Когда показывать картинку'));
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(store.settings.imageTiming, ImageTiming.withTranslation);
    expect(find.text('Вместе с переводом'), findsOneWidget);
  });

  testWidgets('without a Serbian voice explains how to install one', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());
    expect(find.text('Сербского нет'), findsOneWidget);
    await _openPage(tester, 'Голос');
    final hint = find.textContaining('Синтез речи → Google');

    await tester.scrollUntilVisible(hint, 200);

    expect(hint, findsOneWidget);
  });

  testWidgets('with Serbian voices offers them', (tester) async {
    final store = await testStore();
    await pumpScreen(
      tester,
      store,
      const SettingsScreen(),
      speech: RecordingSpeech(),
    );
    await _openPage(tester, 'Голос');

    final voice = find.widgetWithText(ListTile, 'Голос');
    await _tapVisible(tester, voice);
    await tester.tap(find.text('sr-test-voice'));
    await tester.pumpAndSettle();
    expect(store.settings.voiceName, 'sr-test-voice');

    await _tapVisible(tester, voice);
    await tester.tap(find.text('Системный, сербский'));
    await tester.pumpAndSettle();
    expect(store.settings.voiceName, isNull);
  });

  testWidgets('resetting all progress asks first', (tester) async {
    final store = await testStore(
      progress: [card('voda', LearningState.learning)],
    );
    await pumpScreen(tester, store, const SettingsScreen());
    await _openPage(tester, 'Данные');

    await _tapVisible(tester, find.text('Сбросить весь прогресс'));
    await tester.tap(find.text('Отмена'));
    await tester.pumpAndSettle();
    expect(store.stateOf('voda'), LearningState.learning);

    await _tapVisible(tester, find.text('Сбросить весь прогресс'));
    await tester.tap(find.text('Сбросить'));
    await tester.pumpAndSettle();
    expect(store.stateOf('voda'), LearningState.newWord);
    expect(await store.services.progress.allProgress(), isEmpty);
    expect(find.text('Прогресс сброшен'), findsOneWidget);
  });

  testWidgets('marked errors show their number and open the list', (
    tester,
  ) async {
    final store = await testStore();
    await store.reportError(ErrorReport(wordId: 'voda', at: testNow));
    await pumpScreen(tester, store, const SettingsScreen());
    await _openPage(tester, 'Данные');

    await tester.scrollUntilVisible(find.text('1 слово'), 200);
    await _tapVisible(tester, find.text('Помеченные ошибки'));

    expect(find.widgetWithText(AppBar, 'Помеченные ошибки'), findsOneWidget);
  });

  testWidgets('the help opens «Как это работает» and «Как читать»', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());

    await _tapVisible(tester, find.text('Как это работает'));
    expect(find.byType(HowItWorksScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Как читать'));
    expect(find.byType(HowToReadScreen), findsOneWidget);
  });

  testWidgets('«Источники» is honest and lists licenses', (tester) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());
    await _openPage(tester, 'О приложении');

    await _tapVisible(tester, find.text('Источники'));

    expect(find.byType(SourcesScreen), findsOneWidget);
    expect(find.textContaining('Носитель языка'), findsOneWidget);
    expect(find.text('srLex 1.3'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Лицензии'), 200);
    expect(find.text('Onest'), findsOneWidget);
    expect(find.text('Lora'), findsOneWidget);

    await tester.tap(find.text('Лицензии'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}

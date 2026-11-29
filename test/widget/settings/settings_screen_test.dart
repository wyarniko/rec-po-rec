import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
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

/// Settings as stored, not only in memory.
Future<AppSettings> _saved(AppStore store) => store.services.settings.load();

void main() {
  testWidgets('switches are saved', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

    for (final title in [
      'Показывать ударение',
      'Строгая проверка',
      'Повторять из всех категорий',
      'Озвучивать сразу',
      'Инвертировать свайпы',
    ]) {
      await _tapVisible(tester, find.text(title));
    }

    for (final settings in [store.settings, await _saved(store)]) {
      expect(settings.showStress, isFalse);
      expect(settings.strictCheck, isTrue);
      expect(settings.reviewAllCategories, isTrue);
      expect(settings.autoSpeak, isTrue);
      expect(settings.invertSwipes, isTrue);
    }
    expect(find.text('Сейчас: влево — «не знаю»'), findsOneWidget);
  });

  testWidgets('a value picked from a list is saved and shown', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

    await _tapVisible(tester, find.text('Письмо'));
    await tester.tap(find.text('Только латиница'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Направление повторения'));
    await tester.tap(find.text('Оба направления'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Цель дня'));
    await tester.tap(find.text('15 новых слов'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Порог освоения'));
    await tester.tap(find.text('90 дней'));
    await tester.pumpAndSettle();

    final saved = await _saved(store);
    expect(saved.script, ScriptMode.latinOnly);
    expect(saved.reviewDirection, DirectionMode.both);
    expect(saved.dailyGoal, 15);
    expect(saved.masteryThresholdDays, 90);
    expect(find.text('15 новых слов'), findsOneWidget);
  });

  testWidgets('a dismissed choice changes nothing', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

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

    await _tapVisible(tester, find.text('Голос'));
    await tester.tap(find.text('sr-test-voice'));
    await tester.pumpAndSettle();
    expect(store.settings.voiceName, 'sr-test-voice');

    await _tapVisible(tester, find.text('Голос'));
    await tester.tap(find.text('Системный, сербский'));
    await tester.pumpAndSettle();
    expect(store.settings.voiceName, isNull);
  });

  testWidgets('resetting all progress asks first', (tester) async {
    final store = await testStore(
      progress: [card('voda', LearningState.learning)],
    );
    await pumpScreen(tester, store, const SettingsScreen());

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

    await tester.scrollUntilVisible(find.text('1 слово'), 200);
    await _tapVisible(tester, find.text('Помеченные ошибки'));

    expect(find.widgetWithText(AppBar, 'Помеченные ошибки'), findsOneWidget);
  });

  testWidgets('«Как читать» and the version are in «О приложении»', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());

    await tester.scrollUntilVisible(find.text('Версия'), 200);
    await _tapVisible(tester, find.text('Как читать'));

    expect(find.byType(HowToReadScreen), findsOneWidget);
  });

  testWidgets('«Источники» is honest and lists licenses', (tester) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());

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

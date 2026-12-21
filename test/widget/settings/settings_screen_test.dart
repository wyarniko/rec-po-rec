import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/settings/appearance_settings_screen.dart';
import 'package:rec_po_rec/features/settings/card_preview.dart';
import 'package:rec_po_rec/features/settings/data_settings_screen.dart';
import 'package:rec_po_rec/features/settings/help_settings_screen.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/settings/lesson_settings_screen.dart';
import 'package:rec_po_rec/features/settings/settings_screen.dart';
import 'package:rec_po_rec/features/settings/sources_screen.dart';
import 'package:rec_po_rec/features/settings/speech_settings_screen.dart';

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
  testWidgets('the tab leads to the pages by what they are about', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      await testStore(),
      const SettingsScreen(),
      speech: RecordingSpeech(),
    );
    expect(find.text('Сербский голос · обычная скорость'), findsOneWidget);

    for (final (title, page) in [
      ('Занятие', LessonSettingsScreen),
      ('Оформление', AppearanceSettingsScreen),
      ('Озвучка', SpeechSettingsScreen),
      ('Данные', DataSettingsScreen),
      ('Справка и о приложении', HelpSettingsScreen),
    ]) {
      await _tapVisible(tester, find.text(title));
      expect(find.byType(page), findsOneWidget, reason: title);
      await tester.tap(find.byTooltip('Назад'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('the tab says when there is no Serbian voice', (tester) async {
    await pumpScreen(tester, await testStore(), const SettingsScreen());

    expect(find.text('Сербского голоса нет'), findsOneWidget);
  });

  testWidgets('the daily goal changes on the tab itself', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());
    expect(find.text('Обычный темп · 70 слов в неделю'), findsOneWidget);

    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();

    expect((await _saved(store)).dailyGoal, 15);
    expect(find.text('Интенсивно · 105 слов в неделю'), findsOneWidget);
  });

  testWidgets('a stored goal that is not offered is kept', (tester) async {
    final store = await testStore(settings: onboarded.copyWith(dailyGoal: 7));
    await pumpScreen(tester, store, const SettingsScreen());

    expect(find.text('7 в день · 49 слов в неделю'), findsOneWidget);
    expect(store.settings.dailyGoal, 7);
  });

  testWidgets('with a large font the choices become radio rows', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final store = await testStore();
    await pumpScreen(tester, store, const SettingsScreen());

    expect(find.byType(SegmentedButton<int>), findsNothing);
    await _tapVisible(tester, find.text('20'));

    expect((await _saved(store)).dailyGoal, 20);
  });

  testWidgets('switches are saved', (tester) async {
    final store = await testStore();
    await pumpScreen(tester, store, const LessonSettingsScreen());

    for (final title in ['Строгая проверка', 'Повторять из всех категорий']) {
      await _tapVisible(tester, find.text(title));
    }

    for (final settings in [store.settings, await _saved(store)]) {
      expect(settings.strictCheck, isTrue);
      expect(settings.reviewAllCategories, isTrue);
    }
  });

  testWidgets('«Куда смахивать «Знаю»» picks the side of swipes', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const LessonSettingsScreen());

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

  testWidgets('one choice of what to recall serves learning and review', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const LessonSettingsScreen());

    await _tapVisible(tester, find.text('Перевод'));

    final saved = await _saved(store);
    expect(saved.learningDirection, DirectionMode.recognition);
    expect(saved.reviewDirection, DirectionMode.recognition);
  });

  testWidgets('«На повторении — иначе» splits the choice and joins it back', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const LessonSettingsScreen());

    await _tapVisible(tester, find.text('На повторении — иначе'));
    // The first list is for learning, the second for review.
    await _tapVisible(tester, find.text('И то и другое').last);
    await _tapVisible(tester, find.text('Перевод').first);
    var saved = await _saved(store);
    expect(saved.learningDirection, DirectionMode.recognition);
    expect(saved.reviewDirection, DirectionMode.both);

    await _tapVisible(tester, find.text('На повторении — иначе'));
    saved = await _saved(store);
    expect(saved.reviewDirection, DirectionMode.recognition);
    expect(find.text('И то и другое'), findsOneWidget);
  });

  testWidgets('mastery and the language of new words change in place', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const LessonSettingsScreen());

    await _tapVisible(tester, find.text('По-русски'));
    await _tapVisible(tester, find.text('90'));

    final saved = await _saved(store);
    expect(saved.selectionLanguage, SelectionLanguage.russian);
    expect(saved.masteryThresholdDays, 90);
    expect(find.textContaining('дошла до 90 дней'), findsOneWidget);
  });

  testWidgets('the sample card follows the script, stress and picture', (
    tester,
  ) async {
    final store = await testStore();
    await pumpScreen(tester, store, const AppearanceSettingsScreen());
    // The card and all the choices are in view together.
    tester.view.physicalSize = const Size(1170, 5000);
    await tester.pumpAndSettle();
    Finder onCard(String text) => find.descendant(
      of: find.byType(CardPreview),
      matching: find.text(text),
    );
    expect(onCard('voda'), findsOneWidget);
    expect(onCard('вода'), findsNWidgets(2));

    await _tapVisible(tester, find.text('Латиница'));
    // Only the translation is left in Cyrillic.
    expect(onCard('вода'), findsOneWidget);

    await _tapVisible(tester, find.text('Показывать ударение'));
    await _tapVisible(tester, find.text('Никогда'));
    final saved = await _saved(store);
    expect(saved.script, ScriptMode.latinOnly);
    expect(saved.showStress, isFalse);
    expect(saved.imageTiming, ImageTiming.never);
  });

  testWidgets('resetting all progress asks first', (tester) async {
    final store = await testStore(
      progress: [card('voda', LearningState.learning)],
    );
    await pumpScreen(tester, store, const DataSettingsScreen());

    expect(find.textContaining('Начато 1 слово'), findsOneWidget);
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
    // Nothing is left to reset.
    expect(find.textContaining('сбрасывать нечего'), findsOneWidget);
  });

  testWidgets('«Справка» opens «Как это работает» and «Как читать»', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HelpSettingsScreen());

    await _tapVisible(tester, find.text('Как это работает'));
    expect(find.byType(HowItWorksScreen), findsOneWidget);
    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Как читать'));
    expect(find.byType(HowToReadScreen), findsOneWidget);
  });

  testWidgets('«Источники» is honest and lists licenses', (tester) async {
    await pumpScreen(tester, await testStore(), const HelpSettingsScreen());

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

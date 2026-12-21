import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/data_settings_screen.dart';
import 'package:rec_po_rec/features/settings/speech_cache_tile.dart';
import 'package:rec_po_rec/features/settings/speech_engine_tile.dart';
import 'package:rec_po_rec/features/settings/speech_settings_screen.dart';

import '../shell/shell_test_support.dart';
import 'fake_speech.dart';

const _russianVoice = 'Читать русским голосом (приблизительно)';
const _check = 'Проверить: «Dobar dan»';

/// Shows the page on a screen tall enough for all of it.
Future<void> _pump(
  WidgetTester tester,
  AppStore store,
  FakeSpeech speech,
) async {
  await pumpScreen(tester, store, const SpeechSettingsScreen(), speech: speech);
  tester.view.physicalSize = const Size(1170, 5000);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(SimpleDialog), matching: find.text(text));

SwitchListTile _switch(WidgetTester tester) =>
    tester.widget(find.widgetWithText(SwitchListTile, _russianVoice));

void main() {
  testWidgets('with a Serbian voice offers the engine, the voice and a check', (
    tester,
  ) async {
    final store = await testStore();
    final speech = FakeSpeech(engines: [googleSerbian], engine: googleSerbian);
    await _pump(tester, store, speech);

    expect(find.text(SpeechEngineTile.title), findsOneWidget);
    expect(find.text('Автоматически: Google'), findsOneWidget);
    expect(find.text('Сербский голос найден'), findsOneWidget);
    expect(find.text('Сербского голоса нет'), findsNothing);
    expect(find.text(_russianVoice), findsNothing);

    await _tap(tester, find.text(_check));
    expect(speech.spoken, ['Dobar dan']);

    await _tap(tester, find.text('Голос'));
    await _tap(tester, _inDialog(serbianVoice.name));
    expect(store.settings.voiceName, serbianVoice.name);
  });

  testWidgets('the rate and speaking at once are saved', (tester) async {
    final store = await testStore();
    final speech = FakeSpeech(engines: [googleSerbian], engine: googleSerbian);
    await _pump(tester, store, speech);

    await _tap(tester, find.text('Быстрая'));
    await _tap(tester, find.text('Озвучивать сразу'));

    final saved = await store.services.settings.load();
    expect(saved.speechRate, 0.65);
    expect(saved.autoSpeak, isTrue);
  });

  testWidgets('a voice of another engine shows as the default one', (
    tester,
  ) async {
    final store = await testStore(
      settings: onboarded.copyWith(voiceName: 'voice-of-another-engine'),
    );
    final speech = FakeSpeech(engines: [googleSerbian], engine: googleSerbian);
    await _pump(tester, store, speech);

    expect(find.text('Системный, сербский'), findsOneWidget);
  });

  testWidgets('several engines are listed with their Serbian voice marked', (
    tester,
  ) async {
    final store = await testStore(
      settings: onboarded.copyWith(voiceName: serbianVoice.name),
    );
    final speech = FakeSpeech(
      engines: [googleRussian, rhVoiceSerbian],
      engine: rhVoiceSerbian,
    );
    await _pump(tester, store, speech);
    expect(find.text('Автоматически: RHVoice'), findsOneWidget);

    await _tap(tester, find.text(SpeechEngineTile.title));
    expect(_inDialog('Google'), findsOneWidget);
    expect(_inDialog('Нет сербского голоса\n$googleName'), findsOneWidget);
    expect(_inDialog('Есть сербский голос\n$rhVoiceName'), findsOneWidget);
    await _tap(tester, _inDialog('RHVoice'));

    for (final settings in [
      store.settings,
      await store.services.settings.load(),
    ]) {
      expect(settings.speechEngine, rhVoiceName);
      // Voices belong to an engine.
      expect(settings.voiceName, isNull);
    }
    // The panel at the top and the row name the engine.
    expect(find.text('RHVoice'), findsNWidgets(2));

    await _tap(tester, find.text(SpeechEngineTile.title));
    await _tap(tester, _inDialog('Автоматически'));
    expect(store.settings.speechEngine, isNull);
  });

  testWidgets('without a Serbian voice explains how to get one and offers '
      'a Russian voice', (tester) async {
    final store = await testStore();
    final speech = FakeSpeech(engines: [googleRussian]);
    await _pump(tester, store, speech);

    expect(find.text('Автоматически'), findsOneWidget);
    expect(find.text('Сербского голоса нет'), findsOneWidget);
    await _tap(tester, find.text('Открыть настройки речи'));
    expect(speech.settingsOpened, 1);
    expect(find.textContaining('например RHVoice'), findsOneWidget);
    expect(find.text('Голос'), findsNothing);
    expect(_switch(tester).value, isFalse);

    // Nothing to check and nothing to tune while nothing can speak.
    expect(find.text(_check), findsNothing);
    final rate = tester.widget<SegmentedButton<double>>(
      find.byType(SegmentedButton<double>),
    );
    expect(rate.onSelectionChanged, isNull);

    await _tap(tester, find.text(_russianVoice));
    expect(store.settings.russianVoiceFallback, isTrue);
    expect((await store.services.settings.load()).russianVoiceFallback, isTrue);
    // The fake found no Russian voice either.
    expect(find.text('Русского голоса тоже нет'), findsOneWidget);
  });

  testWidgets('a Russian voice reads when it is turned on', (tester) async {
    final store = await testStore(
      settings: const AppSettings(
        onboardingCompleted: true,
        russianVoiceFallback: true,
      ),
    );
    final speech = FakeSpeech(
      engines: [googleRussian],
      engine: googleRussian,
      readsWithRussianVoice: true,
    );
    await _pump(tester, store, speech);

    expect(find.text('Читает русский голос'), findsOneWidget);
    expect(find.text('Сербского голоса нет'), findsOneWidget);
    expect(_switch(tester).value, isTrue);
    expect(
      find.textContaining('читаются как й, ль, нь, ч, дж'),
      findsOneWidget,
    );
    expect(find.text('Голос'), findsNothing);

    await _tap(tester, find.text(_check));
    expect(speech.spoken, ['Dobar dan']);
  });

  testWidgets('the check shows a spinner while its sound is prepared', (
    tester,
  ) async {
    final store = await testStore();
    final speech = FakeSpeech(engines: [googleSerbian], engine: googleSerbian);
    await _pump(tester, store, speech);

    speech.status.value = const SpeechStatus(preparing: 'Dobar dan');
    await tester.pump();

    expect(find.text('Готовим озвучку…'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.text('Готовим озвучку…'));
    expect(speech.stops, 1);
    expect(speech.spoken, isEmpty);

    speech.status.value = SpeechStatus.idle;
    await tester.pump();
    expect(find.text(_check), findsOneWidget);
  });

  testWidgets('shows the speech cache and clears it', (tester) async {
    final store = await testStore();
    final speech = FakeSpeech(engines: [googleSerbian], engine: googleSerbian)
      ..usage = const SpeechCacheUsage(bytes: 12 * 1024 * 1024, entries: 240);
    await pumpScreen(tester, store, const DataSettingsScreen(), speech: speech);
    // The size is counted after the first frame.
    await tester.pump();

    expect(find.text('Кэш озвучки: 12 МБ, 240 записей'), findsOneWidget);

    await _tap(tester, find.text('Очистить'));

    expect(find.text('Кэш озвучки пуст'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Очистить'))
          .onPressed,
      isNull,
    );
  });

  test('the speech cache size reads in kilobytes or megabytes', () {
    String describe(int bytes, int entries) => SpeechCacheTile.describe(
      SpeechCacheUsage(bytes: bytes, entries: entries),
    );

    expect(describe(40 * 1024, 1), 'Кэш озвучки: 40 КБ, 1 запись');
    expect(describe(1536 * 1024, 3), 'Кэш озвучки: 1,5 МБ, 3 записи');
    expect(describe(100 * 1024 * 1024, 21), 'Кэш озвучки: 100 МБ, 21 запись');
    expect(
      SpeechCacheTile.describe(SpeechCacheUsage.empty),
      'Кэш озвучки пуст',
    );
  });
}

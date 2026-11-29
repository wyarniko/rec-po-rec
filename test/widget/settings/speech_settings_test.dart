import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/speech_engine_tile.dart';
import 'package:rec_po_rec/features/settings/speech_settings.dart';

import '../shell/shell_test_support.dart';
import 'fake_speech.dart';

const _russianVoice = 'Читать русским голосом (приблизительно)';
const _check = 'Проверить озвучку';

Future<void> _pump(WidgetTester tester, AppStore store, FakeSpeech speech) =>
    pumpScreen(
      tester,
      store,
      ListView(children: const [SpeechSettings()]),
      speech: speech,
    );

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
    expect(find.text('Сербского голоса нет'), findsNothing);
    expect(find.text(_russianVoice), findsNothing);

    await _tap(tester, find.text(_check));
    expect(speech.spoken, ['Dobar dan']);

    await _tap(tester, find.text('Голос'));
    await _tap(tester, _inDialog(serbianVoice.name));
    expect(store.settings.voiceName, serbianVoice.name);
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
    expect(find.text('RHVoice'), findsOneWidget);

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
    expect(find.textContaining('Синтез речи → Google'), findsOneWidget);
    expect(find.textContaining('например RHVoice'), findsOneWidget);
    expect(find.text('Голос'), findsNothing);
    expect(_switch(tester).value, isFalse);

    await _tap(tester, find.text(_check));
    expect(speech.spoken, isEmpty);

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
}

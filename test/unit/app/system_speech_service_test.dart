import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/speech_cache.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/system_speech_service.dart';

import 'fake_speech_platform.dart';

/// A cache in a temporary directory, deleted after the test.
SpeechCache _cache() {
  final root = Directory.systemTemp.createTempSync('speech_service');
  addTearDown(() => root.deleteSync(recursive: true));

  return SpeechCache(directory: () async => root);
}

/// A started service over [platform] with the given speech settings.
Future<SystemSpeechService> _started(
  FakeSpeechPlatform platform, {
  String? engine,
  bool russianVoiceFallback = false,
  Duration synthesisLimit = const Duration(seconds: 20),
}) async {
  final speech = SystemSpeechService(
    platform: platform,
    cache: _cache(),
    synthesisLimit: synthesisLimit,
  );
  addTearDown(speech.dispose);
  await speech.configure(
    engine: engine,
    russianVoiceFallback: russianVoiceFallback,
  );
  await speech.init();

  return speech;
}

/// Google with Russian only and RHVoice with Serbian, Google by default:
/// the owner's phone.
FakeSpeechPlatform _serbianInRhVoice() => FakeSpeechPlatform({
  google: FakeEngine(languages: {'ru-RU'}, voices: [russianVoice]),
  rhVoice: FakeEngine(languages: {'sr-RS'}, voices: [serbianVoice]),
}, defaultName: google);

/// Both engines have Serbian.
FakeSpeechPlatform _serbianInBoth() => FakeSpeechPlatform({
  google: FakeEngine(languages: {'sr-RS'}),
  rhVoice: FakeEngine(languages: {'sr-RS'}),
}, defaultName: google);

/// Google with Russian only.
FakeSpeechPlatform _russianOnly() => FakeSpeechPlatform({
  google: FakeEngine(languages: {'ru-RU'}),
}, defaultName: google);

List<(String, bool)> _marks(SpeechService speech) => [
  for (final engine in speech.engines) (engine.name, engine.hasSerbian),
];

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  group('looks for a Serbian voice', () {
    test('in the default engine without starting another one', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(
          languages: {'sr-RS', 'ru-RU'},
          voices: [serbianVoice, latinVoice, russianVoice],
        ),
      }, defaultName: google);

      final speech = await _started(platform);

      expect(speech.isAvailable, isTrue);
      expect(speech.engine?.name, google);
      expect(speech.voices, [serbianVoice, latinVoice]);
      expect(speech.readsWithRussianVoice, isFalse);
      expect(platform.started, isEmpty);
    });

    test('in every engine when the default one has none', () async {
      final platform = _serbianInRhVoice();

      final speech = await _started(platform);

      expect(speech.engine?.name, rhVoice);
      expect(speech.voices, [serbianVoice]);
      expect(_marks(speech), [(google, false), (rhVoice, true)]);
      expect(platform.current, rhVoice);
    });

    test('lists the default engine first', () async {
      final platform = FakeSpeechPlatform({
        other: FakeEngine(),
        google: FakeEngine(languages: {'sr-Latn-RS'}),
      }, defaultName: google);

      final speech = await _started(platform);

      expect(_marks(speech), [(google, true), (other, false)]);
      expect(speech.engine?.serbianLanguage, 'sr-Latn-RS');
    });

    test('names engines as Android shows them', () async {
      final platform = FakeSpeechPlatform(
        {
          'com.kursx.tts': FakeEngine(languages: {'sr-RS'}),
          google: FakeEngine(languages: {'sr-RS'}),
          other: FakeEngine(),
        },
        defaultName: 'com.kursx.tts',
      )..labels = const {other: 'Мой синтезатор'};

      final speech = await _started(platform);

      expect(
        [for (final engine in speech.engines) engine.label],
        ['Tetsy', 'Google', 'Мой синтезатор'],
      );
      expect(speech.engine?.name, 'com.kursx.tts');
    });

    test('by a voice with a Serbian locale', () async {
      const voice = SpeechVoice(name: 'srp-voice', locale: 'srp');
      final platform = FakeSpeechPlatform({
        google: FakeEngine(voices: [voice, russianVoice]),
      }, defaultName: google);

      final speech = await _started(platform);
      await speech.speak('voda');

      expect(speech.voices, [voice]);
      expect(platform.calls, contains('voice srp-voice'));
    });

    test('takes the first engine with one if several have it', () async {
      final speech = await _started(_serbianInBoth());

      expect(speech.engine?.name, google);
    });

    test('takes the engine chosen in the settings', () async {
      final platform = _serbianInBoth();
      final speech = await _started(platform, engine: rhVoice);

      expect(speech.engine?.name, rhVoice);
      expect(platform.current, rhVoice);

      await speech.configure();

      expect(speech.engine?.name, google);
      expect(platform.current, google);
    });

    test('skips the chosen engine if it has no Serbian voice', () async {
      final speech = await _started(_serbianInRhVoice(), engine: google);

      expect(speech.engine?.name, rhVoice);
    });

    test('skips an engine that does not start', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(languages: {'ru-RU'}),
        other: FakeEngine(languages: {'sr-RS'}, broken: true),
        rhVoice: FakeEngine(languages: {'sr-RS'}),
      }, defaultName: google);

      final speech = await _started(platform);

      expect(_marks(speech), [
        (google, false),
        (other, false),
        (rhVoice, true),
      ]);
      expect(speech.engine?.name, rhVoice);
    });

    test('notifies listeners when voices are found', () async {
      final speech = SystemSpeechService(
        platform: _serbianInRhVoice(),
        cache: _cache(),
      );
      addTearDown(speech.dispose);
      var notified = 0;
      speech.addListener(() => notified++);

      await speech.init();

      expect(notified, greaterThan(0));
      expect(speech.isAvailable, isTrue);
    });
  });

  group('speaks', () {
    test('Cyrillic with the rate and the Serbian language', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(languages: {'sr-RS'}),
      }, defaultName: google);
      final speech = await _started(platform);

      await speech.speak('Dobar dan', rate: 0.65);

      expect(platform.calls, [
        'stop file',
        'rate 0.65',
        'language sr-RS',
        'synthesize Добар дан on $google',
        'play',
      ]);
      expect(platform.played, ['Добар дан']);
    });

    test('by the engine itself when it does not write files', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(languages: {'sr-RS'}),
      }, defaultName: google);
      final speech = await _started(platform);
      platform.failSynthesis = true;

      await speech.speak('Dobar dan', rate: 0.65);

      expect(platform.calls, [
        'stop file',
        'rate 0.65',
        'language sr-RS',
        'synthesize Добар дан on $google',
        'rate 0.65',
        'language sr-RS',
        'speak Добар дан on $google',
      ]);
      expect(platform.played, isEmpty);
      expect(speech.isAvailable, isTrue);
    });

    test('with the engine that has a Serbian voice', () async {
      final platform = _serbianInRhVoice();
      final speech = await _started(platform);

      await speech.speak('voda');

      expect(platform.calls, contains('synthesize вода on $rhVoice'));
      expect(platform.played, ['вода']);
    });

    test('with the voice chosen in the settings', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(
          languages: {'sr-RS'},
          voices: [serbianVoice, latinVoice],
        ),
      }, defaultName: google);
      final speech = await _started(platform);

      await speech.speak('voda', voiceName: latinVoice.name);
      await speech.speak('ruka', voiceName: 'voice-of-another-engine');

      expect(platform.calls, contains('voice ${latinVoice.name}'));
      expect(platform.calls.reversed.skip(2).first, 'language sr-RS');
      expect(platform.played, ['вода', 'рука']);
    });

    test('nothing without a Serbian voice', () async {
      final platform = _russianOnly();
      final speech = await _started(platform);

      await speech.speak('voda');

      expect(speech.isAvailable, isFalse);
      expect(platform.calls, isEmpty);
    });
  });

  group('the Russian voice fallback', () {
    test('reads Cyrillic with the Serbian letters replaced', () async {
      final platform = _russianOnly();
      final speech = await _started(platform, russianVoiceFallback: true);

      await speech.speak('injekcija');

      expect(speech.isAvailable, isTrue);
      expect(speech.readsWithRussianVoice, isTrue);
      expect(speech.voices, isEmpty);
      expect(platform.calls, contains('language ru-RU'));
      expect(platform.calls, contains('synthesize инйекцийа on $google'));
      expect(platform.played, ['инйекцийа']);
    });

    test('is turned on and off by the settings', () async {
      final speech = await _started(_russianOnly());

      await speech.configure(russianVoiceFallback: true);
      expect(speech.isAvailable, isTrue);

      await speech.configure();
      expect(speech.isAvailable, isFalse);
    });

    test('is not used when an engine has a Serbian voice', () async {
      final speech = await _started(
        _serbianInRhVoice(),
        russianVoiceFallback: true,
      );

      expect(speech.engine?.name, rhVoice);
      expect(speech.readsWithRussianVoice, isFalse);
    });

    test('does not speak without a Russian voice either', () async {
      final platform = FakeSpeechPlatform({
        google: FakeEngine(),
      }, defaultName: google);

      final speech = await _started(platform, russianVoiceFallback: true);

      expect(speech.isAvailable, isFalse);
    });
  });

  group('engine errors', () {
    test('a failed speak leaves no voice and does not throw', () async {
      final platform = _serbianInRhVoice();
      final speech = await _started(platform);
      platform
        ..failSynthesis = true
        ..failSpeaking = true;

      await speech.speak('voda');

      expect(speech.isAvailable, isFalse);
    });

    test('a failed look-through leaves no voice', () async {
      final platform = _serbianInRhVoice()..failListing = true;

      final speech = await _started(platform);

      expect(speech.isAvailable, isFalse);
      expect(speech.engines, isEmpty);
    });
  });

  group('looks again', () {
    setUp(() {
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
    });

    test('when the app comes back from the background', () async {
      final platform = _russianOnly();
      final speech = await _started(platform);
      platform.installed[google]!.languages = {'sr-RS', 'ru-RU'};

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
        ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpEventQueue();

      expect(speech.isAvailable, isTrue);
      expect(speech.engine?.name, google);
    });

    test('not after a dialog over the app, but on request', () async {
      final platform = _russianOnly();
      final speech = await _started(platform);
      platform.installed[google]!.languages = {'sr-RS'};

      binding
        ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
        ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await pumpEventQueue();
      expect(speech.isAvailable, isFalse);

      await speech.rescan();
      expect(speech.isAvailable, isTrue);
    });

    test('and finds an engine installed meanwhile', () async {
      final platform = _russianOnly();
      final speech = await _started(platform);
      platform.installed[rhVoice] = FakeEngine(languages: {'sr-RS'});

      await speech.rescan();

      expect(_marks(speech), [(google, false), (rhVoice, true)]);
      expect(speech.engine?.name, rhVoice);
    });
  });

  test('the Android speech settings open; a failure is not thrown', () async {
    final platform = _russianOnly();
    final speech = await _started(platform);

    await speech.openSystemSettings();
    expect(platform.calls, contains('open settings'));

    platform.failOpening = true;
    await expectLater(speech.openSystemSettings(), completes);
  });
}

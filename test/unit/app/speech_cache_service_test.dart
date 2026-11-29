import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rec_po_rec/app/speech_cache.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/system_speech_service.dart';

import 'fake_speech_platform.dart';

/// The cached speech of [SystemSpeechService]: synthesis into files, late
/// sounds, the fallback to the engine's own speech and preparation ahead.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late FakeSpeechPlatform platform;

  setUp(() {
    root = Directory.systemTemp.createTempSync('speech_cache_service');
    platform = FakeSpeechPlatform({
      google: FakeEngine(
        languages: {'sr-RS'},
        voices: [serbianVoice, latinVoice],
      ),
    }, defaultName: google);
  });

  tearDown(() => root.deleteSync(recursive: true));

  Future<SystemSpeechService> started({
    Duration synthesisLimit = const Duration(seconds: 20),
  }) async {
    final speech = SystemSpeechService(
      platform: platform,
      cache: SpeechCache(directory: () async => root),
      synthesisLimit: synthesisLimit,
    );
    addTearDown(speech.dispose);
    await speech.init();

    return speech;
  }

  List<String> synthesized() => [
    for (final call in platform.calls)
      if (call.startsWith('synthesize ')) call,
  ];

  /// Waits until the engine was asked to write [text].
  Future<void> writing(String text) async {
    for (var i = 0; i < 200; i++) {
      if (platform.calls.contains('synthesize $text on $google')) return;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    fail('$text was not synthesized');
  }

  File cachedFile() =>
      Directory(p.join(root.path, SpeechCache.folderName))
          .listSync()
          .whereType<File>()
          .single;

  test('synthesizes a text once, then plays its file', () async {
    final speech = await started();

    await speech.speak('voda');
    await speech.speak('voda');

    expect(synthesized(), ['synthesize вода on $google']);
    expect(platform.played, ['вода', 'вода']);
    expect(
      await speech.cacheUsage(),
      isA<SpeechCacheUsage>().having((usage) => usage.entries, 'entries', 1),
    );
  });

  test('another voice or rate makes another file', () async {
    final speech = await started();

    await speech.speak('voda');
    await speech.speak('voda', voiceName: latinVoice.name);
    await speech.speak('voda', voiceName: latinVoice.name);
    await speech.speak('voda', rate: 0.65);

    expect(synthesized(), hasLength(3));
    expect(platform.played, hasLength(4));
    expect((await speech.cacheUsage()).entries, 3);
  });

  test('a sound ready after another request is not played, but kept', () async {
    final speech = await started();
    platform.synthesisGate = Completer();

    final late = speech.speak('voda');
    await writing('вода');
    final next = speech.speak('ruka');
    platform.synthesisGate!.complete();
    await Future.wait([late, next]);

    expect(platform.played, ['рука']);

    await speech.speak('voda');

    expect(synthesized(), hasLength(2));
    expect(platform.played, ['рука', 'вода']);
  });

  test('a sound ready after stop is not played, but kept', () async {
    final speech = await started();
    platform.synthesisGate = Completer();

    final late = speech.speak('voda');
    await writing('вода');
    await speech.stop();
    platform.synthesisGate!.complete();
    await late;

    expect(platform.played, isEmpty);
    expect((await speech.cacheUsage()).entries, 1);
  });

  test('tells what is being prepared and what sounds', () async {
    final speech = await started();
    final shown = <SpeechStatus>[];
    speech.status.addListener(() => shown.add(speech.status.value));

    await speech.speak('voda');
    await speech.speak('voda');

    expect(shown, [
      const SpeechStatus(preparing: 'voda'),
      const SpeechStatus(sounding: 'voda'),
      SpeechStatus.idle,
      const SpeechStatus(sounding: 'voda'),
      SpeechStatus.idle,
    ]);
  });

  test('stop clears what is being prepared', () async {
    final speech = await started();
    platform.synthesisGate = Completer();

    final late = speech.speak('voda');
    await writing('вода');
    expect(speech.status.value, const SpeechStatus(preparing: 'voda'));

    await speech.stop();

    expect(speech.status.value, SpeechStatus.idle);
    platform.synthesisGate!.complete();
    await late;
    expect(speech.status.value, SpeechStatus.idle);
  });

  group('the engine speaks by itself', () {
    test('when writing the file fails', () async {
      final speech = await started();
      platform.failSynthesis = true;

      await speech.speak('voda');

      expect(platform.calls.last, 'speak вода on $google');
      expect(platform.played, isEmpty);
      expect(speech.isAvailable, isTrue);
      expect(speech.status.value, SpeechStatus.idle);
    });

    test('from then on when it writes no speech', () async {
      final speech = await started();
      platform.emptySynthesis = true;

      await speech.speak('voda');
      await speech.speak('ruka');
      await speech.prepare('slovo');

      expect(synthesized(), ['synthesize вода on $google']);
      expect(platform.calls, contains('speak вода on $google'));
      expect(platform.calls.last, 'speak рука on $google');
      expect((await speech.cacheUsage()).entries, 0);
    });

    test('from then on when it runs out of time', () async {
      final speech = await started(
        synthesisLimit: const Duration(milliseconds: 50),
      );
      platform.synthesisGate = Completer();

      await speech.speak('voda');
      await speech.speak('ruka');

      expect(synthesized(), ['synthesize вода on $google']);
      final speaking = platform.calls.skipWhile((call) => call != 'stop');
      expect(speaking, contains('speak вода on $google'));
      expect(platform.calls.last, 'speak рука on $google');
    });

    test(
      'and writes files again after the engines are looked through',
      () async {
        final speech = await started();
        platform.emptySynthesis = true;
        await speech.speak('voda');
        platform.emptySynthesis = false;

        await speech.rescan();
        await speech.speak('voda');

        expect(synthesized(), hasLength(2));
        expect(platform.played, ['вода']);
      },
    );

    test('when the file does not play, and the file is dropped', () async {
      final speech = await started();
      platform.failPlaying = true;

      await speech.speak('voda');

      expect(platform.calls.last, 'speak вода on $google');
      expect((await speech.cacheUsage()).entries, 0);
    });
  });

  test('a broken file is deleted and synthesized again', () async {
    final speech = await started();
    await speech.speak('voda');
    cachedFile().writeAsBytesSync([1, 2, 3]);

    await speech.speak('voda');

    expect(synthesized(), hasLength(2));
    expect(platform.played, ['вода', 'вода']);
  });

  group('prepare', () {
    test('writes the file without playing it', () async {
      final speech = await started();

      await speech.prepare('ruka');

      expect(synthesized(), ['synthesize рука on $google']);
      expect(platform.played, isEmpty);
      expect(speech.status.value, SpeechStatus.idle);

      await speech.speak('ruka');

      expect(synthesized(), hasLength(1));
      expect(platform.played, ['рука']);
    });

    test('waits for speech asked for at the same time', () async {
      final speech = await started();

      await Future.wait([speech.speak('voda'), speech.prepare('ruka')]);

      expect(synthesized(), [
        'synthesize вода on $google',
        'synthesize рука on $google',
      ]);
    });

    test('that has not started is dropped by stop', () async {
      final speech = await started();
      platform.synthesisGate = Completer();

      final speaking = speech.speak('voda');
      await writing('вода');
      final preparing = speech.prepare('ruka');
      await speech.stop();
      platform.synthesisGate!.complete();
      await Future.wait([speaking, preparing]);

      expect(synthesized(), ['synthesize вода on $google']);
    });

    test('does nothing without a voice', () async {
      platform.installed[google]!.languages = {};
      platform.installed[google]!.voices = [];
      final speech = await started();

      await speech.prepare('voda');

      expect(platform.calls, isEmpty);
    });
  });

  test('clears the kept sounds', () async {
    final speech = await started();
    await speech.speak('voda');
    await speech.prepare('ruka');
    expect((await speech.cacheUsage()).entries, 2);

    await speech.clearCache();

    expect((await speech.cacheUsage()).entries, 0);
  });
}

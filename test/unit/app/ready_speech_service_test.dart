import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/ready_speech.dart';
import 'package:rec_po_rec/app/speech_cache.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/system_speech_service.dart';

import 'fake_speech_platform.dart';
import 'memory_asset_bundle.dart';

/// Recordings of `voda` and `Dobar dan`; `kuća` is listed, but its file is
/// missing; the line of `hleb` is broken.
Map<String, List<int>> _recordings() => {
  ReadySpeech.tablePath: utf8.encode(
    'latin\tfile\tvoice\tcheck\n'
    'voda\tvoda.ogg\tKore\tchecked\n'
    'Dobar dan\tdobar-dan.ogg\tPuck\tstress-unchecked\n'
    'kuća\tkuca.ogg\tKore\tchecked\n'
    'hleb\thleb.ogg\n',
  ),
  'assets/speech/voda.ogg': recordingOf('recording voda'),
  'assets/speech/dobar-dan.ogg': recordingOf('recording Dobar dan'),
  'assets/speech/hleb.ogg': recordingOf('recording hleb'),
};

Directory _temporary() {
  final root = Directory.systemTemp.createTempSync('ready_speech_service');
  addTearDown(() => root.deleteSync(recursive: true));

  return root;
}

/// A started service over [platform] with the ready speech of [files].
Future<SystemSpeechService> _started(
  FakeSpeechPlatform platform, {
  Map<String, List<int>>? files,
  bool russianVoiceFallback = false,
}) async {
  final root = _temporary();
  final speech = SystemSpeechService(
    platform: platform,
    cache: SpeechCache(directory: () async => root),
    readySpeech: ReadySpeech(
      bundle: MemoryAssetBundle(files ?? _recordings()),
      directory: () async => root,
    ),
  );
  addTearDown(speech.dispose);
  await speech.configure(russianVoiceFallback: russianVoiceFallback);
  await speech.init();

  return speech;
}

FakeSpeechPlatform _serbian() => FakeSpeechPlatform({
  google: FakeEngine(languages: {'sr-RS'}),
}, defaultName: google);

/// Google with Russian only.
FakeSpeechPlatform _russianOnly() => FakeSpeechPlatform({
  google: FakeEngine(languages: {'ru-RU'}),
}, defaultName: google);

/// What the engine was asked to say or write.
List<String> _engineWork(FakeSpeechPlatform platform) => [
  for (final call in platform.calls)
    if (call.startsWith('speak') || call.startsWith('synthesize')) call,
];

/// Waits until [done]: copying a recording takes real file work.
Future<void> _until(bool Function() done) async {
  for (var turn = 0; turn < 500 && !done(); turn++) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
  expect(done(), isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a word with ready speech', () {
    test('plays its recording, not the engine', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      await speech.speak('voda');
      await speech.speak('Dobar dan');

      expect(platform.played, ['recording voda', 'recording Dobar dan']);
      expect(_engineWork(platform), isEmpty);
    });

    test('plays without any engine', () async {
      final platform = FakeSpeechPlatform({});
      final speech = await _started(platform);
      expect(speech.isAvailable, isFalse);

      await speech.speak('voda');

      expect(platform.played, ['recording voda']);
    });

    test('plays when a Russian voice reads the rest', () async {
      final platform = _russianOnly();
      final speech = await _started(platform, russianVoiceFallback: true);
      expect(speech.readsWithRussianVoice, isTrue);

      await speech.speak('voda');

      expect(platform.played, ['recording voda']);
      expect(_engineWork(platform), isEmpty);
    });

    test('is not synthesized ahead of time', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      await speech.prepare('voda');

      expect(_engineWork(platform), isEmpty);
    });

    test('shows that it sounds, then that nothing does', () async {
      final platform = _serbian()..playGate = Completer();
      final speech = await _started(platform);
      final shown = <SpeechStatus>[];
      speech.status.addListener(() => shown.add(speech.status.value));

      final speaking = speech.speak('voda');
      await _until(() => platform.played.isNotEmpty);
      expect(speech.status.value, const SpeechStatus(sounding: 'voda'));
      platform.playGate!.complete();
      await speaking;

      expect(shown.last, SpeechStatus.idle);
    });
  });

  group('the engine speaks', () {
    test('a text without a recording', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      await speech.speak('hvala');

      expect(platform.played, ['хвала']);
      expect(_engineWork(platform), ['synthesize хвала on $google']);
    });

    test('a word whose recording is missing or listed wrong', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      await speech.speak('kuća');
      await speech.speak('hleb');

      expect(platform.played, ['кућа', 'хлеб']);
    });

    test('a word whose recording does not play, from then on', () async {
      final platform = _serbian()..failPlaying = true;
      final speech = await _started(platform);

      await speech.speak('voda');
      expect(_engineWork(platform), [
        'synthesize вода on $google',
        'speak вода on $google',
      ]);
      platform.failPlaying = false;
      await speech.speak('voda');

      expect(platform.played, ['вода']);
    });

    test('everything when the app has no ready speech', () async {
      final platform = _serbian();
      final speech = await _started(platform, files: {});

      await speech.speak('voda');

      expect(platform.played, ['вода']);
    });

    test('nothing without an engine, if there is no recording', () async {
      final platform = FakeSpeechPlatform({});
      final speech = await _started(platform);

      await speech.speak('hvala');

      expect(platform.played, isEmpty);
    });
  });

  group('stopping', () {
    test('silences the recording', () async {
      final platform = _serbian()..playGate = Completer();
      final speech = await _started(platform);

      final speaking = speech.speak('voda');
      await _until(() => platform.played.isNotEmpty);
      await speech.stop();
      await speaking;

      expect(platform.playGate!.isCompleted, isTrue);
      expect(speech.status.value, SpeechStatus.idle);
    });

    test('keeps a recording asked for before from starting', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      final first = speech.speak('voda');
      final second = speech.speak('Dobar dan');
      await Future.wait([first, second]);

      expect(platform.played, ['recording Dobar dan']);
    });

    test('after a request keeps its recording from starting', () async {
      final platform = _serbian();
      final speech = await _started(platform);

      final speaking = speech.speak('voda');
      await speech.stop();
      await speaking;

      expect(platform.played, isEmpty);
    });
  });
}

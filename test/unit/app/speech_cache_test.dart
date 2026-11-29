import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:rec_po_rec/app/speech_cache.dart';
import 'package:rec_po_rec/app/speech_cache_usage.dart';
import 'package:rec_po_rec/app/speech_utterance.dart';
import 'package:rec_po_rec/core/time/clock.dart';

class _Clock implements Clock {
  DateTime time = DateTime(2026, 11, 28, 10);

  @override
  DateTime now() => time;
}

SpeechUtterance _utterance(String text) =>
    SpeechUtterance(engine: 'engine', text: text, rate: 0.5, language: 'sr');

/// Writes [bytes] bytes to the file at the path given.
Future<void> Function(String) _bytes(int bytes) =>
    (path) => File(path).writeAsBytes(List.filled(bytes, 1));

void main() {
  late Directory root;
  late _Clock clock;
  late SpeechCache cache;

  setUp(() {
    root = Directory.systemTemp.createTempSync('speech_cache');
    clock = _Clock();
    cache = SpeechCache(
      directory: () async => root,
      clock: clock,
      maxBytes: 5000,
    );
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<String> files() => [
    for (final file in Directory(
      p.join(root.path, SpeechCache.folderName),
    ).listSync())
      p.basename(file.path),
  ]..sort();

  Future<File?> store(String text, {int bytes = 2000}) =>
      cache.store(_utterance(text), _bytes(bytes));

  test('keeps a sound under its key and finds it', () async {
    expect(await cache.find(_utterance('вода')), isNull);

    final stored = await store('вода');

    final found = await cache.find(_utterance('вода'));
    expect(found?.path, stored?.path);
    expect(
      found?.path,
      p.join(
        root.path,
        SpeechCache.folderName,
        '${_utterance('вода').key}.wav',
      ),
    );
    expect(found?.lengthSync(), 2000);
    expect(await cache.find(_utterance('рука')), isNull);
  });

  test('keeps nothing when the file holds no speech', () async {
    expect(await store('вода', bytes: 44), isNull);

    expect(await cache.find(_utterance('вода')), isNull);
    expect(files(), isEmpty);
  });

  test('keeps nothing when writing fails', () async {
    Future<void> failing(String path) async {
      File(path).writeAsBytesSync(List.filled(2000, 1));
      throw const FileSystemException('engine failed');
    }

    await expectLater(
      cache.store(_utterance('вода'), failing),
      throwsA(isA<FileSystemException>()),
    );

    expect(files(), isEmpty);
  });

  test('a file too short to hold speech is deleted when found', () async {
    final stored = await store('вода');
    stored!.writeAsBytesSync([1, 2, 3]);

    expect(await cache.find(_utterance('вода')), isNull);
    expect(files(), isEmpty);
  });

  test('deletes the files played longest ago over the limit', () async {
    await store('вода');
    clock.time = clock.time.add(const Duration(minutes: 1));
    final ruka = await store('рука');
    clock.time = clock.time.add(const Duration(minutes: 1));
    // «вода» is played again: «рука» is now the one played longest ago.
    await cache.touch((await cache.find(_utterance('вода')))!);
    clock.time = clock.time.add(const Duration(minutes: 1));

    await store('слово');

    expect(await cache.find(_utterance('рука')), isNull);
    expect(ruka!.existsSync(), isFalse);
    expect(await cache.find(_utterance('вода')), isNotNull);
    expect(await cache.find(_utterance('слово')), isNotNull);
    expect(
      await cache.usage(),
      const SpeechCacheUsage(bytes: 4000, entries: 2),
    );
  });

  test('keeps a new file even if it alone is over the limit', () async {
    await store('вода');

    await store('рука', bytes: 6000);

    expect(await cache.find(_utterance('вода')), isNull);
    expect(await cache.find(_utterance('рука')), isNotNull);
  });

  test('counts and clears the kept sounds', () async {
    expect(await cache.usage(), SpeechCacheUsage.empty);
    await store('вода');
    await store('рука', bytes: 1500);

    expect(
      await cache.usage(),
      const SpeechCacheUsage(bytes: 3500, entries: 2),
    );

    await cache.clear();

    expect(await cache.usage(), SpeechCacheUsage.empty);
    expect(files(), isEmpty);
  });
}

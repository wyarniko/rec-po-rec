import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/ready_speech.dart';

import 'fake_speech_platform.dart';
import 'memory_asset_bundle.dart';

const _table =
    'latin\tfile\tvoice\tcheck\n'
    'voda\tvoda.ogg\tKore\tchecked\n'
    'kuća\tkuca.ogg\tKore\tchecked\n';

/// Ready speech over [files] that copies into a temporary directory.
ReadySpeech _ready(Map<String, List<int>> files) {
  final root = Directory.systemTemp.createTempSync('ready_speech');
  addTearDown(() => root.deleteSync(recursive: true));

  return ReadySpeech(
    bundle: MemoryAssetBundle(files),
    directory: () async => root,
  );
}

void main() {
  test('finds the recording of a word as a file', () async {
    final ready = _ready({
      ReadySpeech.tablePath: utf8.encode(_table),
      'assets/speech/voda.ogg': recordingOf('rec voda'),
    });

    final file = await ready.find('voda');

    expect(FakeSpeechPlatform.textOf(file!.path), 'rec voda');
  });

  test('finds nothing for a text without a recording', () async {
    final ready = _ready({
      ReadySpeech.tablePath: utf8.encode(_table),
      'assets/speech/voda.ogg': recordingOf('rec voda'),
    });

    expect(await ready.find('Voda'), isNull);
    expect(await ready.find('hleb'), isNull);
  });

  test('finds nothing without the table', () async {
    final ready = _ready({'assets/speech/voda.ogg': recordingOf('rec voda')});

    await ready.load();

    expect(await ready.find('voda'), isNull);
  });

  test('finds nothing when the sound file is missing', () async {
    final ready = _ready({ReadySpeech.tablePath: utf8.encode(_table)});

    expect(await ready.find('kuća'), isNull);
  });

  test('reads the table and copies a file once', () async {
    final bundle = MemoryAssetBundle({
      ReadySpeech.tablePath: utf8.encode(_table),
      'assets/speech/voda.ogg': recordingOf('rec voda'),
    });
    final root = Directory.systemTemp.createTempSync('ready_speech');
    addTearDown(() => root.deleteSync(recursive: true));
    final ready = ReadySpeech(bundle: bundle, directory: () async => root);

    await ready.load();
    await ready.find('voda');
    await ready.find('voda');

    expect(bundle.loaded, [ReadySpeech.tablePath, 'assets/speech/voda.ogg']);
  });

  test('replaces a copy left by an earlier version', () async {
    final root = Directory.systemTemp.createTempSync('ready_speech');
    addTearDown(() => root.deleteSync(recursive: true));
    File('${root.path}/${ReadySpeech.folderName}/voda.ogg')
      ..createSync(recursive: true)
      ..writeAsBytesSync(recordingOf('old voda'));
    final ready = ReadySpeech(
      bundle: MemoryAssetBundle({
        ReadySpeech.tablePath: utf8.encode(_table),
        'assets/speech/voda.ogg': recordingOf('rec voda'),
      }),
      directory: () async => root,
    );

    final file = await ready.find('voda');

    expect(FakeSpeechPlatform.textOf(file!.path), 'rec voda');
  });

  test('a rejected recording is not offered again', () async {
    final ready = _ready({
      ReadySpeech.tablePath: utf8.encode(_table),
      'assets/speech/voda.ogg': recordingOf('rec voda'),
    })..reject('voda');

    expect(await ready.find('voda'), isNull);
  });
}

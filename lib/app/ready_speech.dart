import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rec_po_rec/app/ready_speech_table.dart';

/// Recordings of words that come with the app, listed in the table at
/// [tablePath] (`docs/adr/0002-pregenerated-audio-pipeline.md`).
///
/// The player takes files, not assets: a recording is copied from the app
/// into [folderName] of the support directory the first time it is asked
/// for in a run, so that a recording changed by an update is never played
/// from an old copy.
///
/// Without the table there is no ready speech: [find] finds nothing.
class ReadySpeech {
  new({AssetBundle? bundle, this.directory = getApplicationSupportDirectory})
    : _bundle = bundle ?? rootBundle;

  /// Asset folder of the table and the sound files.
  static const assetFolder = 'assets/speech';

  static const tablePath = '$assetFolder/ready.tsv';

  /// Folder of the copies inside [directory].
  static const folderName = 'ready-speech';

  /// The directory the copies' folder lives in; tests pass a temporary one.
  final Future<Directory> Function() directory;

  final AssetBundle _bundle;

  Future<Map<String, ReadyRecording>>? _table;

  /// Copies made in this run, by file name; `null` when the copy failed.
  final _copies = <String, Future<File?>>{};

  /// Texts whose recordings did not play.
  final _rejected = <String>{};

  /// Reads the table, once: call at start so that the first word sounds
  /// without waiting for it.
  Future<void> load() async {
    await _tableOf();
  }

  /// The recording of [latin] as a file, `null` when there is none or it
  /// cannot be read.
  Future<File?> find(String latin) async {
    if (_rejected.contains(latin)) return null;
    final recording = (await _tableOf())[latin];
    if (recording == null) return null;

    return await (_copies[recording.file] ??= _copy(recording.file));
  }

  /// The recording of [latin] did not play: it is not offered again in this
  /// run.
  void reject(String latin) {
    _rejected.add(latin);
  }

  Future<Map<String, ReadyRecording>> _tableOf() => _table ??= _read();

  Future<Map<String, ReadyRecording>> _read() async {
    final String text;
    try {
      text = await _bundle.loadString(tablePath, cache: false);
    } on Object {
      // No ready speech in this build.
      return const {};
    }

    return await Isolate.run(() => ReadySpeechTable.parse(text));
  }

  /// Copies the sound file [name] out of the app; it gets its name only
  /// once complete.
  Future<File?> _copy(String name) async {
    try {
      final data = await _bundle.load('$assetFolder/$name');
      final folder = Directory(p.join((await directory()).path, folderName));
      await folder.create(recursive: true);
      final file = File(p.join(folder.path, name));
      final partial = File('${file.path}.part');
      await partial.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );

      return await partial.rename(file.path);
    } on Object catch (error) {
      debugPrint('Ready speech $name is not readable: $error');

      return null;
    }
  }
}

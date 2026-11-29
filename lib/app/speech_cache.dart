import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rec_po_rec/app/speech_cache_usage.dart';
import 'package:rec_po_rec/app/speech_utterance.dart';
import 'package:rec_po_rec/core/time/clock.dart';

/// Synthesized speech kept on the device, in [folderName] of the app's
/// support directory: one WAV file per [SpeechUtterance.key]. A text is
/// synthesized once and then plays from its file without the engine.
///
/// A file appears under its name only once it is complete. When the files
/// take more than [maxBytes], the ones played longest ago are deleted: a
/// file's modification time is the time it was last played ([touch]).
///
/// Directory listings run in a background isolate, off the interface.
class SpeechCache {
  new({
    this.directory = getApplicationSupportDirectory,
    this.clock = const SystemClock(),
    this.maxBytes = defaultMaxBytes,
  });

  /// Folder of the sound files inside [directory].
  static const folderName = 'speech-cache';

  static const int defaultMaxBytes = 100 * 1024 * 1024;

  /// A shorter file holds no speech: a WAV header alone is 44 bytes.
  static const minBytes = 1024;

  static const _extension = '.wav';

  /// The directory the cache folder lives in; tests pass a temporary one.
  final Future<Directory> Function() directory;

  /// Stamps a file when it is played.
  final Clock clock;

  /// Size the files are trimmed to.
  final int maxBytes;

  Future<Directory>? _folder;

  /// Files being written, for their temporary names.
  var _writes = 0;

  /// The kept sound of [utterance], `null` when there is none. A file too
  /// short to hold speech is deleted.
  Future<File?> find(SpeechUtterance utterance) async {
    final file = await _fileOf(utterance);
    final length = await _lengthOf(file);
    if (length == null) return null;
    if (length >= minBytes) return file;
    await _delete(file);

    return null;
  }

  /// Has [write] fill a new file, at the path it is given, with the sound
  /// of [utterance], and keeps it; `null` when the file is too short to
  /// hold speech. Rethrows what [write] throws. The file gets its name only
  /// once complete, so a sound cut short is never played.
  Future<File?> store(
    SpeechUtterance utterance,
    Future<void> Function(String path) write,
  ) async {
    final file = await _fileOf(utterance);
    final partial = File('${file.path}.${_writes++}.part');
    try {
      await write(partial.path);
      if ((await _lengthOf(partial) ?? 0) < minBytes) return null;
      final kept = await partial.rename(file.path);
      await touch(kept);
      await trim(keep: kept.path);

      return kept;
    } finally {
      await _delete(partial);
    }
  }

  /// Marks [file] as played now, so it is deleted last.
  Future<void> touch(File file) async {
    try {
      await file.setLastModified(clock.now());
    } on FileSystemException {
      // Gone meanwhile: nothing to mark.
    }
  }

  /// Deletes [file], a sound that does not play.
  Future<void> remove(File file) => _delete(file);

  /// Deletes the files played longest ago until the rest take no more than
  /// [maxBytes]; the file at [keep] stays.
  Future<void> trim({String? keep}) async {
    final folder = await _folderOf();
    await _trimInBackground(folder.path, maxBytes, keep);
  }

  Future<SpeechCacheUsage> usage() async {
    final folder = await _folderOf();

    return await _usageInBackground(folder.path);
  }

  /// Deletes every kept sound.
  Future<void> clear() async {
    final folder = await _folderOf();
    await _clearInBackground(folder.path);
  }

  Future<File> _fileOf(SpeechUtterance utterance) async =>
      File(p.join((await _folderOf()).path, '${utterance.key}$_extension'));

  /// The cache folder, created once; looked for again after a failure.
  Future<Directory> _folderOf() async {
    try {
      return await (_folder ??= _createFolder());
    } on Object {
      _folder = null;
      rethrow;
    }
  }

  Future<Directory> _createFolder() async {
    final folder = Directory(p.join((await directory()).path, folderName));
    await folder.create(recursive: true);

    return folder;
  }

  static Future<int?> _lengthOf(File file) async {
    try {
      return await file.length();
    } on FileSystemException {
      return null;
    }
  }

  static Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Already gone.
    }
  }

  // The isolates get only the strings and numbers they need: a closure made
  // in an instance method may hold more than it uses.

  static Future<void> _trimInBackground(
    String folder,
    int limit,
    String? keep,
  ) => Isolate.run(() => _trimFolder(folder, limit, keep));

  static Future<SpeechCacheUsage> _usageInBackground(String folder) =>
      Isolate.run(() => _usageOf(folder));

  static Future<void> _clearInBackground(String folder) =>
      Isolate.run(() => _clearFolder(folder));

  static void _trimFolder(String folder, int limit, String? keep) {
    final sounds = _soundsIn(folder)
      ..sort((one, other) => one.modified.compareTo(other.modified));
    var total = sounds.fold(0, (sum, sound) => sum + sound.bytes);
    for (final sound in sounds) {
      if (total <= limit) return;
      if (sound.file.path != keep) {
        _deleteNow(sound.file);
        total -= sound.bytes;
      }
    }
  }

  static SpeechCacheUsage _usageOf(String folder) {
    final sounds = _soundsIn(folder);

    return SpeechCacheUsage(
      bytes: sounds.fold(0, (sum, sound) => sum + sound.bytes),
      entries: sounds.length,
    );
  }

  /// Deletes every file of the folder, unfinished ones included.
  static void _clearFolder(String folder) =>
      _filesIn(folder).forEach(_deleteNow);

  static List<_Sound> _soundsIn(String folder) => [
    for (final file in _filesIn(folder))
      if (p.extension(file.path) == _extension) ?_soundOf(file),
  ];

  static _Sound? _soundOf(File file) {
    try {
      final stat = file.statSync();

      return (file: file, bytes: stat.size, modified: stat.modified);
    } on FileSystemException {
      return null;
    }
  }

  static Iterable<File> _filesIn(String folder) {
    try {
      return Directory(folder).listSync().whereType<File>();
    } on FileSystemException {
      return const [];
    }
  }

  static void _deleteNow(File file) {
    try {
      file.deleteSync();
    } on FileSystemException {
      // Already gone.
    }
  }
}

typedef _Sound = ({File file, int bytes, DateTime modified});

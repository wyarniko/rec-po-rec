import 'dart:convert';

import 'package:flutter/foundation.dart';

/// The table that comes with the ready speech: which word each recording
/// says (`docs/adr/0002-pregenerated-audio-pipeline.md`).
///
/// Tab-separated UTF-8 text, one recording per line, under the [header]:
///
/// - `latin` — the Serbian text of the word in Latin, as the dictionary
///   has it;
/// - `file` — name of the sound file next to the table;
/// - `voice` — the voice that recorded it;
/// - `check` — [StressCheck.checked] or [StressCheck.unchecked].
///
/// A line that does not fit is skipped; the first line for a text wins.
abstract final class ReadySpeechTable {
  static const header = 'latin\tfile\tvoice\tcheck';

  static const _columns = 4;

  /// Recordings by the Latin text they say.
  static Map<String, ReadyRecording> parse(String text) {
    final table = <String, ReadyRecording>{};
    for (final line in const LineSplitter().convert(text)) {
      final row = line == header ? null : _row(line);
      if (row != null) table.putIfAbsent(row.latin, () => row.recording);
    }

    return table;
  }

  static ({String latin, ReadyRecording recording})? _row(String line) {
    final fields = [for (final field in line.split('\t')) field.trim()];
    if (fields.length != _columns) return null;
    final [latin, file, voice, mark] = fields;
    final check = StressCheck.parse(mark);
    if (latin.isEmpty || !_isFileName(file) || check == null) return null;

    return (
      latin: latin,
      recording: ReadyRecording(file: file, voice: voice, check: check),
    );
  }

  /// A plain name: the file lies next to the table.
  static bool _isFileName(String name) =>
      name.isNotEmpty &&
      !name.startsWith('.') &&
      !name.contains('/') &&
      !name.contains(r'\');
}

/// One recording of the ready speech.
@immutable
class ReadyRecording {
  const new({required this.file, required this.voice, required this.check});

  /// Name of the sound file next to the table.
  final String file;

  /// The voice that recorded it.
  final String voice;

  /// What the automated check found.
  final StressCheck check;

  @override
  bool operator ==(Object other) =>
      other is ReadyRecording &&
      other.file == file &&
      other.voice == voice &&
      other.check == check;

  @override
  int get hashCode => Object.hash(file, voice, check);

  @override
  String toString() => 'ReadyRecording($file, $voice, ${check.mark})';
}

/// How far the automated check got with a recording.
enum StressCheck {
  /// The right word, stressed on the right syllable.
  checked('checked'),

  /// The right word; the stress was not compared with anything.
  unchecked('stress-unchecked');

  new(this.mark);

  /// How the table writes it.
  final String mark;

  static StressCheck? parse(String mark) =>
      values.where((check) => check.mark == mark).firstOrNull;
}

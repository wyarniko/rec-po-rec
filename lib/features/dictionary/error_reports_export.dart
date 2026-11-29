import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Saves [content] as the file [fileName]; returns whether it was saved,
/// `false` when the person cancelled.
typedef TextFileSaver = Future<bool> Function(String fileName, String content);

/// The file of the marked errors: a header, then a line per word with its
/// id, Serbian text, translation, comment and date, fields separated by
/// `;`. A field with `;`, a quote or a line break is quoted, as the import
/// reads it.
abstract final class ErrorReportsExport {
  static const header = 'id;слово;перевод;комментарий;дата';

  /// The file for [reports]; [wordOf] finds the word of a report, hidden
  /// ones included.
  static String content(
    List<ErrorReport> reports,
    Word? Function(String wordId) wordOf,
  ) => [
    header,
    for (final report in reports) _line(report, wordOf(report.wordId)),
    '',
  ].join('\n');

  /// «rec-po-rec-oshibki-2026-11-28.csv».
  static String fileName(DateTime now) => 'rec-po-rec-oshibki-${_day(now)}.csv';

  /// «2026-11-28 10:05».
  static String stamp(DateTime at) =>
      '${_day(at)} ${_two(at.hour)}:${_two(at.minute)}';

  /// Saves the file through the system dialog.
  static Future<bool> save(String fileName, String content) async {
    final uri = await FilePicker.saveFile(
      fileName: fileName,
      bytes: utf8.encode(content),
      mimeType: 'text/csv',
    );

    return uri != null;
  }

  static String _line(ErrorReport report, Word? word) => [
    report.wordId,
    ..._wordFields(word),
    report.comment ?? '',
    stamp(report.at),
  ].map(_field).join(';');

  /// The Serbian text and translation; empty for a word no longer there.
  static List<String> _wordFields(Word? word) =>
      word == null ? const ['', ''] : [word.serbian, word.translation];

  static String _field(String value) => value.contains(RegExp('[;"\r\n]'))
      ? '"${value.replaceAll('"', '""')}"'
      : value;

  static String _day(DateTime at) =>
      '${at.year}-${_two(at.month)}-${_two(at.day)}';

  static String _two(int value) => value.toString().padLeft(2, '0');
}

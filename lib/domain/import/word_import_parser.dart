import 'dart:convert';

import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/import/word_import_error.dart';
import 'package:rec_po_rec/domain/import/word_import_result.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Reads words from a CSV or TXT file. See `docs/product/dictionary.md#импорт`.
///
/// One word per line, fields separated by `;`:
///
/// ```text
/// слово;перевод
/// слово;перевод;пример;перевод примера
/// ```
///
/// Empty lines are skipped, a byte order mark is dropped, fields are trimmed
/// and lose quotes around them (`"a;b"` is one field, `""` inside it is a
/// quote), empty fields at the end of a line are ignored. Serbian text in
/// either script is kept in Latin script.
abstract final class WordImportParser {
  static final _lineBreak = RegExp(r'\r\n|\r|\n');

  static final _field = RegExp(r'[ \t]*"((?:[^"]|"")*)"[ \t]*(?=;|$)|([^;]*)');

  static const _replacement = '\uFFFD';

  static const _byteOrderMark = '\uFEFF';

  /// Reads a file's bytes as UTF-8; lines that are not valid UTF-8 fail with
  /// [WordImportErrorReason.invalidEncoding].
  static WordImportResult parseBytes(List<int> bytes) =>
      parse(utf8.decode(bytes, allowMalformed: true));

  static WordImportResult parse(String content) {
    final words = <ImportedWord>[];
    final errors = <WordImportError>[];
    final text = content.startsWith(_byteOrderMark)
        ? content.substring(1)
        : content;
    final lines = text.split(_lineBreak);
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) continue;
      final fields = _fields(line);
      final reason = _problemOf(line, fields);
      if (reason == null) {
        words.add(_word(fields, i + 1));
      } else {
        errors.add(WordImportError(line: i + 1, reason: reason, text: line));
      }
    }

    return WordImportResult(words: words, errors: errors);
  }

  /// Splits a line into trimmed, unquoted fields without empty ones at the
  /// end beyond the first two.
  static List<String> _fields(String line) {
    final fields = <String>[];
    for (var position = 0; position <= line.length;) {
      final match = _field.matchAsPrefix(line, position)!;
      fields.add(_unquote(match));
      position = match.end + 1;
    }
    while (fields.length > 2 && fields.last.isEmpty) {
      fields.removeLast();
    }

    return fields;
  }

  /// The text of a field: inside the quotes, `""` read as `"`, or as it is.
  static String _unquote(Match field) {
    final quoted = field[1]?.replaceAll('""', '"');

    return (quoted ?? field[2]!).trim();
  }

  static WordImportErrorReason? _problemOf(String line, List<String> fields) {
    if (line.contains(_replacement)) {
      return WordImportErrorReason.invalidEncoding;
    }

    return _shapeProblem(fields) ?? _contentProblem(fields);
  }

  static WordImportErrorReason? _shapeProblem(List<String> fields) =>
      switch (fields) {
        [_, _, _] || [_, _, '', _] => WordImportErrorReason.incompleteExample,
        [_, _] || [_, _, _, _] => null,
        _ => WordImportErrorReason.fieldCount,
      };

  static WordImportErrorReason? _contentProblem(List<String> fields) {
    if (fields[0].isEmpty) return WordImportErrorReason.missingSerbian;
    if (fields[1].isEmpty) return WordImportErrorReason.missingTranslation;
    final serbian = [fields[0], if (fields.length == 4) fields[2]];

    return serbian.any(_hasForeignLetters)
        ? WordImportErrorReason.nonSerbianLetters
        : null;
  }

  /// Whether [text] keeps Cyrillic letters after conversion to Latin: they
  /// are not in the Serbian alphabet.
  static bool _hasForeignLetters(String text) =>
      Transliterator.isCyrillic(Transliterator.toLatin(text));

  static ImportedWord _word(List<String> fields, int line) => ImportedWord(
    line: line,
    serbian: _latin(fields[0]),
    translation: TextNormalizer.squeeze(fields[1]),
    example: fields.length == 4
        ? Example(
            serbian: _latin(fields[2]),
            russian: TextNormalizer.squeeze(fields[3]),
          )
        : null,
  );

  static String _latin(String text) => Transliterator.toLatin(
    TextNormalizer.squeeze(TextNormalizer.composeDiacritics(text)),
  );
}

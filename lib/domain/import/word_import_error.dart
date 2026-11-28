import 'package:flutter/foundation.dart';

/// A line of an import file that could not be read as a word.
@immutable
class WordImportError {
  const new({required this.line, required this.reason, required this.text});

  /// 1-based line number in the file.
  final int line;

  final WordImportErrorReason reason;

  /// The line as it is in the file.
  final String text;

  @override
  bool operator ==(Object other) =>
      other is WordImportError &&
      other.line == line &&
      other.reason == reason &&
      other.text == text;

  @override
  int get hashCode => Object.hash(line, reason, text);

  @override
  String toString() => 'WordImportError($line, ${reason.name}: $text)';
}

/// Why a line of an import file is not a word.
enum WordImportErrorReason {
  /// The line is not `слово;перевод` or `слово;перевод;пример;перевод
  /// примера`.
  fieldCount,

  /// The example or its translation is missing.
  incompleteExample,

  missingSerbian,

  missingTranslation,

  /// The Serbian word or example has letters of neither Serbian script, such
  /// as `ы` or `й`.
  nonSerbianLetters,

  /// The file is not in UTF-8.
  invalidEncoding,
}

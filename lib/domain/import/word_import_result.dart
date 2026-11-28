import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/import/word_import_error.dart';

/// What an import file holds: the words read and the lines that failed.
@immutable
class WordImportResult {
  const new({required this.words, required this.errors});

  /// Words in the order of the file.
  final List<ImportedWord> words;

  /// Failed lines in the order of the file.
  final List<WordImportError> errors;
}

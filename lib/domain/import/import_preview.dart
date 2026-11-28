import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';

/// The preview shown before an import: how many words are new and how many
/// are already there.
@immutable
class ImportPreview {
  const new({required this.newWords, required this.existingWords});

  /// Splits [imported] by whether [existing] already has the word. Serbian
  /// text is compared by [TextNormalizer.serbianKey]: in either script,
  /// ignoring case and spacing, but not diacritics. A word repeated in the
  /// file is new on its first line and existing after it.
  factory of(Iterable<ImportedWord> imported, Iterable<Word> existing) {
    final known = {
      for (final word in existing) TextNormalizer.serbianKey(word.serbian),
    };
    final fresh = <ImportedWord>[];
    final repeated = <ImportedWord>[];
    for (final word in imported) {
      final isNew = known.add(TextNormalizer.serbianKey(word.serbian));
      (isNew ? fresh : repeated).add(word);
    }

    return ImportPreview(newWords: fresh, existingWords: repeated);
  }

  /// Words to add, in the order of the file.
  final List<ImportedWord> newWords;

  /// Words that are already there, in the order of the file.
  final List<ImportedWord> existingWords;

  int get newCount => newWords.length;

  int get existingCount => existingWords.length;
}

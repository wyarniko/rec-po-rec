import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';

/// A sentence for the form drills (ADR 0004): [form] of a word stands in
/// [serbian] once, as a whole word, and fills the cells [cells] of the
/// word's form tables.
@immutable
class FormSentence {
  const new({
    required this.form,
    required this.cells,
    required this.serbian,
    required this.russian,
  });

  /// The form in lower case, as in the word's form tables.
  final String form;

  /// Cells of the word's tables that the form fills in this sentence; more
  /// than one when the sentence does not tell them apart.
  final List<FormCell> cells;

  /// Sentence in Latin script.
  final String serbian;

  final String russian;

  static final _word = RegExp(r'[\p{L}\p{N}]+', unicode: true);

  /// [serbian] around the [form]: the text before it, the form as written
  /// (capitalized at the start of a sentence) and the text after it; `null`
  /// when the form is not a whole word of the sentence.
  ({String before, String form, String after})? get gap {
    for (final match in _word.allMatches(serbian)) {
      final written = match.group(0)!;
      if (written.toLowerCase() == form) {
        return (
          before: serbian.substring(0, match.start),
          form: written,
          after: serbian.substring(match.end),
        );
      }
    }

    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is FormSentence &&
      other.form == form &&
      listEquals(other.cells, cells) &&
      other.serbian == serbian &&
      other.russian == russian;

  @override
  int get hashCode =>
      Object.hash(form, Object.hashAll(cells), serbian, russian);
}

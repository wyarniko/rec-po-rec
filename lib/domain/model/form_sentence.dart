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

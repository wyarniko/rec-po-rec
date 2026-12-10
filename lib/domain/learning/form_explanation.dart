import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// What the form of an open form card is (ADR 0004, decision 1): «sam —
/// настоящее время, 1-е лицо, ед. ч. от biti». Built from the Russian
/// labels of the word's tables; there is no Serbian text of its own.
@immutable
class FormExplanation {
  const new({
    required this.form,
    required this.cells,
    this.variants = const [],
  });

  /// The explanation of [card] as it stands in [sentence]: every cell the
  /// sentence may fill is named.
  factory of(FormCard card, FormSentence sentence) {
    final word = card.word;

    return FormExplanation(
      form: card.form,
      cells: [for (final cell in sentence.cells) cellLabel(word, cell)],
      variants: _variants(word, sentence),
    );
  }

  /// The form in lower case.
  final String form;

  /// One label per cell: «настоящее время, 1-е лицо, ед. ч.».
  final List<String> cells;

  /// Other spellings of the same cells: `jesam` for `sam`. They are right
  /// answers too.
  final List<String> variants;

  /// The cells as one line: «род. … ед. ч.; именительный падеж, мн. ч.».
  String get cellsText => cells.join('; ');

  /// Answers accepted in the gap: the form and its [variants].
  List<String> get answers => [form, ...variants];

  /// The label of [cell] of [word]: the table, the row and the column, so
  /// that it reads as one phrase («родительный падеж, ед. ч.»).
  static String cellLabel(Word word, FormCell cell) {
    final table = word.forms[cell.table];
    final row = table.rows[cell.row].label;
    final column = table.columns[cell.column];

    return switch (table.title) {
      'Падежи' => '$row падеж, $column',
      'Единственное число' => '$row падеж, ед. ч., $column',
      'Множественное число' => '$row падеж, мн. ч., $column',
      final title => '${_lowerFirst(title)}, $row, $column',
    };
  }

  static List<String> _variants(Word word, FormSentence sentence) {
    final variants = <String>{
      for (final cell in sentence.cells) ...FormCard.spellingsIn(word, cell),
    }..remove(sentence.form);

    return variants.toList();
  }

  static String _lowerFirst(String text) =>
      text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);
}

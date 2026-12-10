import 'dart:math';

import 'package:rec_po_rec/domain/learning/form_explanation.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';

/// Options of «выбор из вариантов» for a form card (ADR 0004, decision 1):
/// the right form of [explanation] and up to `count - 1` other forms of the
/// same word, shuffled with [random]. Other spellings of the right cells
/// are right answers too, so they are never offered as wrong ones; no form
/// is offered twice. Fewer options come back when the word has few forms.
List<String> formChoiceOptions({
  required FormCard card,
  required FormExplanation explanation,
  required Random random,
  int count = 4,
}) {
  final right = explanation.answers.toSet();
  final others = {
    for (final cell in _cellsOf(card))
      for (final spelling in FormCard.spellingsIn(card.word, cell))
        if (!right.contains(spelling) && !spelling.contains(' ')) spelling,
  }.toList()..shuffle(random);

  return [explanation.form, ...others.take(count - 1)]..shuffle(random);
}

Iterable<FormCell> _cellsOf(FormCard card) sync* {
  for (final (index, table) in card.word.forms.indexed) {
    for (var row = 0; row < table.rows.length; row++) {
      for (var column = 0; column < table.rows[row].values.length; column++) {
        yield FormCell(table: index, row: row, column: column);
      }
    }
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// An item of the «⋮» menu of a word card.
enum WordAction {
  report('Пометить ошибку', Icons.flag_outlined),
  edit('Править', Icons.edit_outlined),
  revert('Вернуть исходное', Icons.restore),
  delete('Удалить', Icons.delete_outline),
  hide('Скрыть', Icons.visibility_off_outlined);

  new(this.label, this.icon);

  final String label;

  final IconData icon;

  /// The menu of [word]: «Вернуть исходное» for an edited built-in word;
  /// an own word is deleted, a built-in one hidden.
  static List<WordAction> of(Word word) => [
    WordAction.report,
    WordAction.edit,
    if (word.isEdited) WordAction.revert,
    if (word.isCustom) WordAction.delete else WordAction.hide,
  ];
}

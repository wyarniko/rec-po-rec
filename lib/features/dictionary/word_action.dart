import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// An action on a word card: «Править» and «Пометить ошибку» are buttons
/// on the card, the rest are in its «⋮» menu.
enum WordAction {
  edit('Править', Icons.edit_outlined),
  report('Пометить ошибку', Icons.flag_outlined),
  revert('Вернуть исходное', Icons.restore),
  delete('Удалить', Icons.delete_outline),
  hide('Скрыть', Icons.visibility_off_outlined);

  new(this.label, this.icon);

  final String label;

  final IconData icon;

  /// The buttons on every word card.
  static const List<WordAction> buttons = [WordAction.edit, WordAction.report];

  /// The menu of [word]: «Вернуть исходное» for an edited built-in word;
  /// an own word is deleted, a built-in one hidden.
  static List<WordAction> menuOf(Word word) => [
    if (word.isEdited) WordAction.revert,
    if (word.isCustom) WordAction.delete else WordAction.hide,
  ];
}

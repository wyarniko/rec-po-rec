import 'package:flutter/foundation.dart';

/// A cell of a word's form tables: indices into `Word.forms`, the table's
/// rows and its columns.
@immutable
class FormCell {
  const new({required this.table, required this.row, required this.column});

  final int table;

  final int row;

  final int column;

  @override
  bool operator ==(Object other) =>
      other is FormCell &&
      other.table == table &&
      other.row == row &&
      other.column == column;

  @override
  int get hashCode => Object.hash(table, row, column);
}

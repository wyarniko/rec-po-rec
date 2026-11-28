import 'package:flutter/foundation.dart';

/// One table of the "Формы" block, for example "Настоящее время".
///
/// Cells hold Serbian text in Latin script; an empty cell means the form
/// does not exist or the sources lack it.
@immutable
class FormTable {
  const new({required this.title, required this.columns, required this.rows});

  /// Russian title of the table.
  final String title;

  /// Russian column headers, for example `ед. ч.` and `мн. ч.`.
  final List<String> columns;

  final List<FormRow> rows;
}

/// A row of a [FormTable]: a Russian label and one value per column.
@immutable
class FormRow {
  const new({required this.label, required this.values});

  final String label;

  final List<String> values;
}

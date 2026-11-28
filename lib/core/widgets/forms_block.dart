import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Expandable block «Формы» with the inflection tables of a word. Draws
/// nothing when there are no tables.
///
/// Cells follow [script]: Cyrillic for [ScriptMode.cyrillicOnly], Latin
/// otherwise. An empty cell shows a dash.
class FormsBlock extends StatelessWidget {
  const new({
    required this.tables,
    this.script = ScriptMode.both,
    this.initiallyExpanded = false,
    super.key,
  });

  static const title = 'Формы';

  final List<FormTable> tables;

  final ScriptMode script;

  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    if (tables.isEmpty) return const SizedBox.shrink();

    return ExpansionTile(
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      initiallyExpanded: initiallyExpanded,
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(bottom: 8),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      shape: const Border(),
      collapsedShape: const Border(),
      children: [
        for (final table in tables)
          _FormTableView(table: table, script: script),
      ],
    );
  }
}

class _FormTableView extends StatelessWidget {
  const new({required this.table, required this.script});

  static const _cellPadding = EdgeInsets.fromLTRB(0, 6, 12, 6);

  final FormTable table;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = table.rows.fold(
      table.columns.length,
      (widest, row) => math.max(widest, row.values.length),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 4),
          child: Text(table.title, style: _headerStyle(theme)),
        ),
        Table(
          columnWidths: const {0: IntrinsicColumnWidth()},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside: BorderSide(color: AppPalette.of(context).outline),
          ),
          children: [
            if (table.columns.isNotEmpty) _header(theme, width),
            for (final row in table.rows) _row(theme, row, width),
          ],
        ),
      ],
    );
  }

  TableRow _header(ThemeData theme, int width) => TableRow(
    children: [
      const SizedBox.shrink(),
      for (var column = 0; column < width; column++)
        _Cell(_at(table.columns, column), _headerStyle(theme)),
    ],
  );

  TableRow _row(ThemeData theme, FormRow row, int width) => TableRow(
    children: [
      _Cell(
        row.label,
        theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      for (var column = 0; column < width; column++)
        _Cell(
          _value(_at(row.values, column)),
          TextStyle(
            fontFamily: AppTheme.serbianFontFamily,
            fontSize: 16,
            color: theme.colorScheme.onSurface,
          ),
        ),
    ],
  );

  TextStyle? _headerStyle(ThemeData theme) => theme.textTheme.labelMedium
      ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

  String _at(List<String> values, int index) =>
      index < values.length ? values[index] : '';

  String _value(String latin) {
    if (latin.isEmpty) return '—';

    return script == ScriptMode.cyrillicOnly
        ? Transliterator.toCyrillic(latin)
        : latin;
  }
}

class _Cell extends StatelessWidget {
  const new(this.text, this.style);

  final String text;

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _FormTableView._cellPadding,
      child: Text(text, style: style),
    );
  }
}

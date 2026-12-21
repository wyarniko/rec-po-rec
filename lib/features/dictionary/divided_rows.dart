import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Rows of a panel with hairlines between them, under an optional
/// [caption].
class DividedRows extends StatelessWidget {
  const new({required this.children, this.caption, super.key});

  final List<Widget> children;

  /// Name of the group the rows belong to: «Общение».
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final title = caption;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) RowsCaption(title),
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const RowDivider(),
          child,
        ],
      ],
    );
  }
}

/// Hairline between two rows, from the text to the edge of the panel.
class RowDivider extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, indent: 16, color: AppPalette.of(context).surface2);
}

/// Name of a group inside its panel, over the rows.
class RowsCaption extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

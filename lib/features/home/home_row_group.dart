import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Lines of the home screen in one white block, separated by hairlines.
class HomeRowGroup extends StatelessWidget {
  const new(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Panel(
      bordered: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(indent: 16),
            row,
          ],
        ],
      ),
    );
  }
}

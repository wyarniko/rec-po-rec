import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/dictionary/divided_rows.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Rows in one panel that are built only when they come into view: a list
/// of all words has over a thousand.
class SliverPanelList extends StatelessWidget {
  const new({
    required this.itemCount,
    required this.itemBuilder,
    this.caption,
    super.key,
  });

  final int itemCount;

  final NullableIndexedWidgetBuilder itemBuilder;

  /// Name of the group over the rows.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final title = caption;
    final head = title == null ? 0 : 1;

    return DecoratedSliver(
      decoration: ShapeDecoration(
        color: Panel.colorOf(context),
        shape: Panel.shapeOf(context),
      ),
      sliver: SliverList.builder(
        itemCount: itemCount + head,
        itemBuilder: (context, index) => index < head
            ? RowsCaption(title!)
            : _Row(
                first: index == 0,
                last: index == itemCount + head - 1,
                divided: index > head,
                child: itemBuilder(context, index - head),
              ),
      ),
    );
  }
}

/// A row with the ink of its taps kept inside the corners of the panel.
class _Row extends StatelessWidget {
  const new({
    required this.first,
    required this.last,
    required this.divided,
    required this.child,
  });

  static const _corner = Radius.circular(Panel.radius);

  final bool first;

  final bool last;

  final bool divided;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      clipBehavior: first || last ? Clip.antiAlias : Clip.none,
      shape: RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(
          top: first ? _corner : Radius.zero,
          bottom: last ? _corner : Radius.zero,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [if (divided) const RowDivider(), ?child],
      ),
    );
  }
}

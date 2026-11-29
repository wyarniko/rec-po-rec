import 'package:flutter/material.dart';

/// Content of a bottom sheet: rows that scroll when they do not fit in
/// [maxShare] of the screen, and an optional [footer] that stays.
class SheetList extends StatelessWidget {
  const new({
    required this.children,
    this.footer,
    this.maxShare = 0.75,
    super.key,
  });

  final List<Widget> children;

  final Widget? footer;

  /// Share of the screen height the sheet may take.
  final double maxShare;

  @override
  Widget build(BuildContext context) {
    final bottom = footer;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * maxShare,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(child: Column(children: children)),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

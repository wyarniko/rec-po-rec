import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/session/session_card_sheet.dart';

/// Content of the session card: a [SessionCardSheet] filled by
/// [children], spread from top to bottom when they fit and scrolled when
/// they do not (an open card, a small screen).
class CardScrollBody extends StatelessWidget {
  const new({
    required this.children,
    this.alignment = MainAxisAlignment.spaceBetween,
    this.spacing = 16,
    super.key,
  });

  static const double padding = 20;

  final List<Widget> children;

  final MainAxisAlignment alignment;

  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SessionCardSheet(
      builder: (constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(padding),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: _minHeight(constraints)),
          child: Column(
            mainAxisAlignment: alignment,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: spacing,
            children: children,
          ),
        ),
      ),
    );
  }

  /// Height the content fills inside the padding.
  static double _minHeight(BoxConstraints constraints) =>
      constraints.hasBoundedHeight
      ? max(0, constraints.maxHeight - 2 * padding)
      : 0;
}

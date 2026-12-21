import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';

/// Content of the session card: a white [CardSurface] filled by
/// [children], spread from top to bottom when they fit and scrolled when
/// they do not (an open card, a small screen with the keyboard up).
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
    return SizedBox.expand(
      child: CardSurface(
        padding: EdgeInsets.zero,
        child: ClipRSuperellipse(
          borderRadius: CardSurface.borderRadius,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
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

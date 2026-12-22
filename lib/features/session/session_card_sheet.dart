import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';

/// The sheet of a session card: a [CardSurface] as large as the room it is
/// given, with its content clipped to the corners. [builder] gets that room.
class SessionCardSheet extends StatelessWidget {
  const new({required this.builder, super.key});

  final Widget Function(BoxConstraints constraints) builder;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CardSurface(
        padding: EdgeInsets.zero,
        child: ClipRSuperellipse(
          borderRadius: CardSurface.borderRadius,
          child: LayoutBuilder(
            builder: (context, constraints) => builder(constraints),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// The card: an opaque white sheet with continuous corners and a soft,
/// plum-tinted shadow. The base of the session card and the word card.
///
/// The card is content, so it is never glass (ADR 0005): it stays solid for
/// reading and cheap to move under the finger.
///
/// The surface is a [Material], so ink splashes of buttons inside it stay
/// visible.
class CardSurface extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(24),
    super.key,
  });

  /// Corner radius of a card in the design.
  static const double radius = 32;

  static const borderRadius = BorderRadius.all(Radius.circular(radius));

  /// Shape of the card: a superellipse, like the corners of the screen.
  static const shape = RoundedSuperellipseBorder(borderRadius: borderRadius);

  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: AppPalette.of(context).cardShadow,
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        shape: shape,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

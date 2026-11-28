import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// White card with a soft shadow: the base of the session card and the word
/// card.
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
  static const double radius = 28;

  static const borderRadius = BorderRadius.all(Radius.circular(radius));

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
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: borderRadius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

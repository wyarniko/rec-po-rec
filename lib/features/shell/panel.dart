import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// White rounded block of the home, statistics and settings screens, with
/// an optional hairline border.
///
/// The surface is a [Material], so ink splashes of tiles inside it stay
/// visible.
class Panel extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.bordered = false,
    super.key,
  });

  static const double radius = 20;

  static const borderRadius = BorderRadius.all(Radius.circular(radius));

  final Widget child;

  final EdgeInsetsGeometry padding;

  /// Draws the hairline border of the design's home screen.
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final border = bordered
        ? BorderSide(color: AppPalette.of(context).outline)
        : BorderSide.none;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: borderRadius, side: border),
      child: Padding(padding: padding, child: child),
    );
  }
}

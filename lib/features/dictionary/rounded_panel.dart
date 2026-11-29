import 'package:flutter/material.dart';

/// A section of the design: a white surface with corners of 20 that clips
/// the ripple of [onTap].
class RoundedPanel extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.color,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  static const borderRadius = BorderRadius.all(Radius.circular(20));

  final Widget child;

  /// Makes the whole panel a button.
  final VoidCallback? onTap;

  /// The surface; white (`surfaceContainerLowest`) when `null`.
  final Color? color;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final tap = onTap;

    return Material(
      color: color ?? Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: tap == null ? content : InkWell(onTap: tap, child: content),
    );
  }
}

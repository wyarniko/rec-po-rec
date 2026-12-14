import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// A section of the dictionary: a [Panel] surface that clips the ripple of
/// [onTap].
class RoundedPanel extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.color,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;

  /// Makes the whole panel a button.
  final VoidCallback? onTap;

  /// The surface; the frosted panel surface when `null`.
  final Color? color;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    final tap = onTap;

    return Material(
      color: color ?? Panel.colorOf(context),
      shape: Panel.shapeOf(context),
      clipBehavior: Clip.antiAlias,
      child: tap == null ? content : InkWell(onTap: tap, child: content),
    );
  }
}

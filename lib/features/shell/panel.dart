import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Rounded block of content on the home, statistics and settings screens:
/// a frosted surface over the backdrop, without blur and without a shadow,
/// with a hairline of light around it (ADR 0005). Content is never glass:
/// glass is kept for the controls that float above it.
///
/// The surface is a [Material], so ink splashes of tiles inside it stay
/// visible.
class Panel extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    super.key,
  });

  static const double radius = 26;

  static const borderRadius = BorderRadius.all(Radius.circular(radius));

  final Widget child;

  final EdgeInsetsGeometry padding;

  /// Fill of a panel; solid with «Повышенная контрастность».
  static Color colorOf(BuildContext context) =>
      MediaQuery.highContrastOf(context)
      ? Theme.of(context).colorScheme.surfaceContainerLowest
      : GlassStyle.of(context).panel;

  /// Shape of a panel with its hairline; [side] replaces the hairline, for
  /// example to mark a selected option.
  static ShapeBorder shapeOf(BuildContext context, {BorderSide? side}) =>
      RoundedSuperellipseBorder(
        borderRadius: borderRadius,
        side: side ?? BorderSide(color: _rimOf(context)),
      );

  static Color _rimOf(BuildContext context) =>
      MediaQuery.highContrastOf(context)
      ? Theme.of(context).colorScheme.outline
      : GlassStyle.of(context).panelRim;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorOf(context),
      clipBehavior: Clip.antiAlias,
      shape: shapeOf(context),
      child: Padding(padding: padding, child: child),
    );
  }
}

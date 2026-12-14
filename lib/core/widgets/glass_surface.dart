import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// A piece of glass for a control that floats above the content: the tab
/// bar, the buttons and tabs of the session, the search field (ADR 0005).
///
/// What is behind is blurred and its colors lifted, then lit: a light fill,
/// a sheen on the upper half and a rim that catches the light at the top
/// left. Content panels never use it: they sit on `GlassStyle.panel`.
///
/// [blur] costs a backdrop pass on every frame, so it is off where only the
/// still backdrop is behind the glass, as on the session screen: there the
/// fill and the rim alone look the same. With «Повышенная контрастность»
/// on the glass turns into a solid surface with a visible border.
class GlassSurface extends StatelessWidget {
  const new({
    required this.child,
    this.borderRadius = capsule,
    this.blur = true,
    this.elevated = true,
    this.tint,
    super.key,
  });

  /// Corners of a capsule: as round as the height allows.
  static const capsule = BorderRadius.all(Radius.circular(999));

  static final _filter = ImageFilter.compose(
    outer: ColorFilter.matrix(_saturationMatrix(GlassStyle.saturation)),
    inner: ImageFilter.blur(
      sigmaX: GlassStyle.blurSigma,
      sigmaY: GlassStyle.blurSigma,
    ),
  );

  final Widget child;

  final BorderRadius borderRadius;

  /// Blurs what is behind; off where only the still backdrop is there.
  final bool blur;

  /// Casts a soft shadow: the glass floats.
  final bool elevated;

  /// Fill instead of `GlassStyle.tint`, for a tinted, prominent control.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final style = GlassStyle.of(context);
    final solid = MediaQuery.highContrastOf(context);
    final look = solid ? _GlassLook.solid(context) : _GlassLook.of(style, tint);

    Widget body = CustomPaint(
      painter: _GlassPainter(look: look, borderRadius: borderRadius),
      child: child,
    );
    if (blur && !solid) {
      body = BackdropFilter.grouped(filter: _filter, child: body);
    }
    body = ClipRRect(borderRadius: borderRadius, child: body);
    if (!elevated) return body;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: style.shadow,
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: body,
    );
  }
}

/// A color matrix that multiplies saturation by [saturation], keeping
/// the luminance (sRGB weights).
List<double> _saturationMatrix(double saturation) {
  const weights = [0.2126, 0.7152, 0.0722];

  return [
    for (var channel = 0; channel < 3; channel++) ...[
      for (var index = 0; index < 3; index++)
        (1 - saturation) * weights[index] + (index == channel ? saturation : 0),
      0,
      0,
    ],
    ...[0, 0, 0, 1, 0],
  ];
}

/// Colors one piece of glass is painted with.
@immutable
class _GlassLook {
  const new({
    required this.fill,
    required this.sheen,
    required this.rimLight,
    required this.rimShade,
  });

  new of(GlassStyle style, Color? tint)
    : fill = tint ?? style.tint,
      sheen = style.sheen,
      rimLight = style.rimLight,
      rimShade = style.rimShade;

  /// High contrast: a solid surface with a border.
  new solid(BuildContext context)
    : fill = Theme.of(context).colorScheme.surfaceContainerHigh,
      sheen = Theme.of(context).colorScheme.surfaceContainerHigh,
      rimLight = Theme.of(context).colorScheme.outline,
      rimShade = Theme.of(context).colorScheme.outline;

  final Color fill;

  final Color sheen;

  final Color rimLight;

  final Color rimShade;

  @override
  bool operator ==(Object other) =>
      other is _GlassLook &&
      other.fill == fill &&
      other.sheen == sheen &&
      other.rimLight == rimLight &&
      other.rimShade == rimShade;

  @override
  int get hashCode => Object.hash(fill, sheen, rimLight, rimShade);
}

class _GlassPainter extends CustomPainter {
  const new({required this.look, required this.borderRadius});

  final _GlassLook look;

  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = borderRadius.toRRect(rect).scaleRadii();
    canvas
      ..drawRRect(shape, Paint()..color = look.fill)
      ..drawRRect(shape, _sheen(rect))
      ..drawRRect(shape.deflate(0.5), _rim(rect));
  }

  Paint _sheen(Rect rect) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [look.sheen, look.sheen.withValues(alpha: 0)],
      stops: const [0, 0.6],
    ).createShader(rect);

  /// Light catches the rim at the top left and, weaker, at the bottom
  /// right; the sides stay dim.
  Paint _rim(Rect rect) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        look.rimLight,
        look.rimShade,
        look.rimShade,
        look.rimLight.withValues(alpha: look.rimLight.a * 0.6),
      ],
      stops: const [0, 0.4, 0.65, 1],
    ).createShader(rect);

  @override
  bool shouldRepaint(_GlassPainter oldDelegate) =>
      oldDelegate.look != look || oldDelegate.borderRadius != borderRadius;
}

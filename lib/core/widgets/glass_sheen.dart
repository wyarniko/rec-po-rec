import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Light on a tinted capsule button: a sheen on its upper half and a rim
/// that catches the light at the top. The button's own color stays under
/// it, so a filled button reads as tinted glass (ADR 0005).
///
/// Used as `ButtonStyle.backgroundBuilder` of every filled button and of
/// the grade buttons.
abstract final class GlassSheen {
  static Widget build(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    if (states.contains(WidgetState.disabled) ||
        MediaQuery.highContrastOf(context)) {
      return child ?? const SizedBox.shrink();
    }

    return CustomPaint(
      painter: _SheenPainter(GlassStyle.of(context)),
      child: child,
    );
  }
}

class _SheenPainter extends CustomPainter {
  const new(this.style);

  final GlassStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.shortestSide / 2),
    );
    // On a saturated fill the light is softer than on clear glass.
    final sheen = style.sheen.withValues(alpha: style.sheen.a * 0.45);
    final rim = style.rimLight.withValues(alpha: style.rimLight.a * 0.5);
    canvas
      ..drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [sheen, sheen.withValues(alpha: 0)],
            stops: const [0, 0.55],
          ).createShader(rect),
      )
      ..drawRRect(
        shape.deflate(0.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [rim, rim.withValues(alpha: 0), rim.withValues(alpha: 0)],
            stops: const [0, 0.5, 1],
          ).createShader(rect),
      );
  }

  @override
  bool shouldRepaint(_SheenPainter oldDelegate) => oldDelegate.style != style;
}

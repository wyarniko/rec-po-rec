import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// The backdrop every page stands on: a warm base lit by three soft lights,
/// plum at the top left, apricot on the right and sage at the bottom
/// (`GlassStyle.glows`). Glass and frosted panels take their color from it.
///
/// It never moves, so it is painted once into its own layer.
class AppBackdrop extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BackdropPainter(GlassStyle.of(context)),
      child: child,
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const new(this.style);

  /// Center and radius (in screen widths) of each light.
  static const _lights = [
    (Alignment(-0.9, -1.05), 1.05),
    (Alignment(1.15, -0.05), 0.95),
    (Alignment(-0.7, 1.1), 1.1),
  ];

  final GlassStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = style.backdrop);
    for (final (index, (center, radius)) in _lights.indexed) {
      final glow = style.glows[index];
      final circle = Rect.fromCircle(
        center: center.withinRect(rect),
        radius: size.width * radius,
      );
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(colors: [glow, glow.withValues(alpha: 0)])
              .createShader(circle),
      );
    }
  }

  @override
  bool shouldRepaint(_BackdropPainter oldDelegate) =>
      oldDelegate.style != style;
}

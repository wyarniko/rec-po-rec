import 'package:flutter/material.dart';

/// The soft scroll edge of Liquid Glass (ADR 0005): content that scrolls
/// toward a bar or a button dissolves over the last [extent] pixels instead
/// of being cut by a hard line.
class ScrollEdgeFade extends StatelessWidget {
  const new({
    required this.child,
    this.top = false,
    this.bottom = true,
    this.extent = 24,
    super.key,
  });

  final Widget child;

  /// Fades the top edge.
  final bool top;

  /// Fades the bottom edge.
  final bool bottom;

  /// Height of the fade.
  final double extent;

  @override
  Widget build(BuildContext context) {
    if (!top && !bottom) return child;

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: _mask,
      child: child,
    );
  }

  Shader _mask(Rect bounds) {
    final share = bounds.height == 0 ? 0.0 : extent / bounds.height;
    const white = Colors.white;
    final clear = white.withValues(alpha: 0);

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        if (top) clear else white,
        white,
        white,
        if (bottom) clear else white,
      ],
      stops: [0, share, 1 - share, 1],
    ).createShader(bounds);
  }
}

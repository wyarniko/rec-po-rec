import 'package:flutter/material.dart';

/// Rounded bar filled to [value] (0–1) with the `primary` color: progress
/// toward the daily goal.
class ProgressBar extends StatelessWidget {
  const new({
    required this.value,
    this.height = 10,
    this.trackColor,
    this.semanticLabel,
    super.key,
  });

  final double value;

  final double height;

  /// Color of the unfilled part; `primaryContainer` by default.
  final Color? trackColor;

  /// Read by screen readers together with the percentage.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filled = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(height / 2);

    return Semantics(
      container: true,
      label: semanticLabel,
      value: '${(filled * 100).round()}%',
      child: ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: trackColor ?? scheme.primaryContainer,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: filled,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: radius,
              ),
              child: SizedBox(height: height),
            ),
          ),
        ),
      ),
    );
  }
}

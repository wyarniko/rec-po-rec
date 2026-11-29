import 'package:flutter/material.dart';

/// Bar of [total] segments with [done] of them filled and the caption
/// «done из total»: progress through a portion of 1–5 words.
class ProgressSegments extends StatelessWidget {
  const new({
    required this.done,
    required this.total,
    this.showCount = true,
    super.key,
  }) : assert(total > 0, 'A portion has at least one word');

  final int done;

  final int total;

  /// Whether the caption «done из total» follows the bar; the screen may
  /// say it in its own words.
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filled = done.clamp(0, total);

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Row(
            spacing: 4,
            children: [
              for (var index = 0; index < total; index++)
                Expanded(child: _Segment(filled: index < filled)),
            ],
          ),
        ),
        if (showCount)
          Text(
            '$filled из $total',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  const new({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? scheme.primary : scheme.outlineVariant,
          borderRadius: const BorderRadius.all(Radius.circular(3)),
        ),
      ),
    );
  }
}

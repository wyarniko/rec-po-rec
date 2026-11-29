import 'package:flutter/material.dart';

/// Title of a statistics block with a note at the right: «Слова · всего
/// 300».
class StatsCardTitle extends StatelessWidget {
  const new(this.title, {required this.trailing, super.key});

  final String title;

  /// The note, usually a [Text]; it moves under the title when both do
  /// not fit on one line.
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 12,
      runSpacing: 4,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        DefaultTextStyle.merge(
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          child: trailing,
        ),
      ],
    );
  }
}

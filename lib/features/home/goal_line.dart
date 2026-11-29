import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/features/shell/progress_bar.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Цель дня: 6 из 10 новых слов · осталось 4» over a bar.
class GoalLine extends StatelessWidget {
  const new({required this.progress, super.key});

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _Texts(progress),
        ProgressBar(
          value: progress.memorized / progress.target,
          height: 8,
          semanticLabel: 'Цель дня',
        ),
      ],
    );
  }
}

/// The count at the start, what is left at the end; on a narrow screen
/// the count wraps and the status stays at the end.
class _Texts extends StatelessWidget {
  const new(this.progress);

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodySmall?.copyWith(
      fontSize: 13,
      color: theme.colorScheme.onSurfaceVariant,
    );
    final target = progress.target;
    final words = plural(target, 'нового слова', 'новых слов', 'новых слов');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 12,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                _count(theme),
                TextSpan(text: ' $words', style: secondary),
              ],
            ),
          ),
        ),
        Text(_status, style: secondary),
      ],
    );
  }

  /// «Цель дня: 6 из 10» in bold.
  TextSpan _count(ThemeData theme) => TextSpan(
    text: 'Цель дня: ${progress.memorized} из ${progress.target}',
    style: theme.textTheme.bodyLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    ),
  );

  /// «осталось 4» or «выполнено».
  String get _status =>
      progress.targetReached ? 'выполнено' : 'осталось ${progress.remaining}';
}

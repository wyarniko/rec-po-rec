import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/progress_bar.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Цель дня» on the home screen: N of M new words memorized today, what
/// is left and a bar.
class DailyGoalCard extends StatelessWidget {
  const new({required this.progress, super.key});

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    final status = progress.targetReached
        ? 'цель выполнена'
        : 'осталось ${countText(progress.remaining, 'слово', 'слова', 'слов')}';

    return Panel(
      bordered: true,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _Header(status: status),
          _GoalCount(memorized: progress.memorized, target: progress.target),
          ProgressBar(
            value: progress.memorized / progress.target,
            semanticLabel: 'Цель дня',
          ),
        ],
      ),
    );
  }
}

/// «ЦЕЛЬ ДНЯ» and what is left; the status moves down on a narrow screen.
class _Header extends StatelessWidget {
  const new({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        const CaptionText('Цель дня'),
        Text(
          status,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// «6 из 10 новых слов запомнено».
class _GoalCount extends StatelessWidget {
  const new({required this.memorized, required this.target});

  final int memorized;

  final int target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final secondary = TextStyle(color: scheme.onSurfaceVariant);
    final words = plural(target, 'нового слова', 'новых слов', 'новых слов');
    final number = TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w600,
      height: 1,
      color: scheme.primary,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$memorized', style: number),
          TextSpan(
            text: '  из $target',
            style: secondary.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          TextSpan(
            text: '  $words запомнено',
            style: secondary.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/progress_bar.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/stats_card_title.dart';

/// «Цель дня» on the statistics screen: N of M new words memorized today.
class GoalSummaryCard extends StatelessWidget {
  const new({required this.progress, super.key});

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StatsCardTitle('Цель дня', trailing: _GoalText(progress)),
          ProgressBar(
            value: progress.memorized / progress.target,
            height: 8,
            trackColor: AppPalette.of(context).surface2,
            semanticLabel: 'Цель дня',
          ),
        ],
      ),
    );
  }
}

/// «6 из 10 новых слов запомнено» with the number accented.
class _GoalText extends StatelessWidget {
  const new(this.progress);

  final DailyProgress progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = progress.target;
    final words = plural(target, 'нового слова', 'новых слов', 'новых слов');

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${progress.memorized}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: scheme.primary,
            ),
          ),
          TextSpan(
            text: ' из $target $words запомнено',
            style: TextStyle(color: scheme.onSurface),
          ),
        ],
      ),
    );
  }
}

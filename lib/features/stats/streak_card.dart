import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/practice_strip.dart';

/// «Серия»: days in a row, the record, the last two calendar weeks and
/// whether today already counts.
class StreakCard extends StatelessWidget {
  const new({
    required this.streak,
    required this.practiceDays,
    required this.now,
    super.key,
  });

  static const _rule = 'Отбор и «Пролистать» в серию не идут.';

  final Streak streak;

  /// Local day numbers with practice.
  final Set<int> practiceDays;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = streak.practicedToday
        ? 'Сегодня засчитан.'
        : 'Сегодня ещё не засчитан: нужен хотя бы один ответ в заучивании '
              'или повторении.';

    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _StreakHeader(streak),
          PracticeStrip(practiceDays: practiceDays, now: now),
          Text(
            '$today $_rule',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakHeader extends StatelessWidget {
  const new(this.streak);

  final Streak streak;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [const CaptionText('Серия'), _DaysInRow(streak.current)],
          ),
        ),
        _Record(best: streak.best),
      ],
    );
  }
}

/// «12 дней подряд» with the number large.
class _DaysInRow extends StatelessWidget {
  const new(this.days);

  final int days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$days',
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              height: 1.05,
              color: theme.colorScheme.primary,
            ),
          ),
          TextSpan(
            text: ' ${plural(days, 'день', 'дня', 'дней')} подряд',
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _Record extends StatelessWidget {
  const new({required this.best});

  final int best;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Рекорд',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(daysText(best), style: theme.textTheme.titleMedium),
      ],
    );
  }
}

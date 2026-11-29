import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/home/time_until.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Two tiles side by side: «Серия» (days and the record) and «Повторение»
/// (words waiting and when the next ones come).
class HomeTiles extends StatelessWidget {
  const new({
    required this.streak,
    required this.review,
    required this.now,
    super.key,
  });

  final Streak streak;

  final ReviewOutlook review;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(child: _StreakTile(streak)),
          Expanded(
            child: _ReviewTile(review: review, now: now),
          ),
        ],
      ),
    );
  }
}

class _StreakTile extends StatelessWidget {
  const new(this.streak);

  final Streak streak;

  @override
  Widget build(BuildContext context) {
    final best = streak.best;
    final current = streak.current;

    return _StatTile(
      icon: Icons.local_fire_department_outlined,
      iconColor: AppPalette.of(context).dontKnow,
      caption: 'Серия',
      value: (current, plural(current, 'день', 'дня', 'дней')),
      note: best == 0 ? 'Начните сегодня' : 'Рекорд — ${daysText(best)}',
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const new({required this.review, required this.now});

  final ReviewOutlook review;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final waiting = review.dueWords;

    return _StatTile(
      icon: Icons.replay,
      iconColor: AppPalette.of(context).know,
      caption: 'Повторение',
      value: (
        waiting,
        plural(waiting, 'слово ждёт', 'слова ждут', 'слов ждут'),
      ),
      note: _next,
    );
  }

  /// «Ещё 7 — через 3 часа».
  String get _next {
    final nextAt = review.nextAt;
    if (nextAt == null) return 'Следующих пока нет';

    return 'Ещё ${review.nextWords} — ${timeUntilText(nextAt.difference(now))}';
  }
}

class _StatTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.iconColor,
    required this.caption,
    required this.value,
    required this.note,
  });

  final IconData icon;

  final Color iconColor;

  final String caption;

  /// The number and the words after it.
  final (int, String) value;

  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;

    return Panel(
      bordered: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(icon, size: 20, color: iconColor),
              Flexible(child: CaptionText(caption)),
            ],
          ),
          _Value(value),
          Text(
            note,
            style: theme.textTheme.bodySmall?.copyWith(color: secondary),
          ),
        ],
      ),
    );
  }
}

/// «12 дней»: the number large, the words after it smaller.
class _Value extends StatelessWidget {
  const new(this.value);

  final (int, String) value;

  @override
  Widget build(BuildContext context) {
    final (number, words) = value;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$number',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
          TextSpan(
            text: ' $words',
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

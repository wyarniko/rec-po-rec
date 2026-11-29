import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/features/home/home_row.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Серия: 12 дней» with whether today counts and the record.
class StreakRow extends StatelessWidget {
  const new({required this.streak, super.key});

  final Streak streak;

  @override
  Widget build(BuildContext context) {
    return HomeRow(
      icon: Icons.local_fire_department_outlined,
      title: 'Серия: ${daysText(streak.current)}',
      subtitle: subtitleOf(streak),
    );
  }

  /// «Сегодня засчитан · рекорд — 21 день», «Рекорд — 21 день» or, before
  /// the first answer, «Начните сегодня».
  static String subtitleOf(Streak streak) {
    final best = streak.best;
    if (best == 0) return 'Начните сегодня';
    final record = daysText(best);

    return streak.practicedToday
        ? 'Сегодня засчитан · рекорд — $record'
        : 'Рекорд — $record';
  }
}

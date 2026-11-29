import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/features/stats/russian_dates.dart';

/// The last [weekCount] calendar weeks, Monday to Sunday, a week per row
/// under the names of the weekdays: days with practice are filled, today
/// is marked, days still ahead are blank.
class PracticeStrip extends StatelessWidget {
  const new({required this.practiceDays, required this.now, super.key});

  static const weekCount = 2;

  /// Local day numbers with practice.
  final Set<int> practiceDays;

  final DateTime now;

  /// Days shown: from the Monday [weekCount] - 1 weeks before this one to
  /// this week's Sunday.
  static List<DateTime> datesAround(DateTime now) {
    final today = startOfLocalDay(now);
    final firstMonday = 1 - today.weekday - 7 * (weekCount - 1);

    return [
      for (var day = 0; day < weekCount * DateTime.daysPerWeek; day++)
        startOfLocalDay(today, plusDays: firstMonday + day),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final dates = datesAround(now);
    const perRow = DateTime.daysPerWeek;

    return Column(
      spacing: 6,
      children: [
        const _WeekdayRow(),
        for (var start = 0; start < dates.length; start += perRow)
          _DaysRow(
            dates: dates.sublist(start, start + perRow),
            practiceDays: practiceDays,
            today: localDayNumber(now),
          ),
      ],
    );
  }
}

/// «Пн» … «Вс».
class _WeekdayRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (final name in weekdayNames)
            Expanded(
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DaysRow extends StatelessWidget {
  const new({
    required this.dates,
    required this.practiceDays,
    required this.today,
  });

  final List<DateTime> dates;

  final Set<int> practiceDays;

  final int today;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        for (final date in dates)
          Expanded(
            child: localDayNumber(date) > today
                ? _FutureCell(date)
                : _DayCell(
                    date: date,
                    practiced: practiceDays.contains(localDayNumber(date)),
                    isToday: localDayNumber(date) == today,
                  ),
          ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const new({
    required this.date,
    required this.practiced,
    required this.isToday,
  });

  final DateTime date;

  final bool practiced;

  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final (fill, side, textColor) = _look(context);

    return Semantics(
      container: true,
      label: _label,
      excludeSemantics: true,
      child: SizedBox(
        height: 32,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fill,
            border: Border.fromBorderSide(side),
            borderRadius: const BorderRadius.all(Radius.circular(10)),
          ),
          child: Center(
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: practiced ? FontWeight.w700 : FontWeight.w400,
                color: textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Fill, border and text color: today is marked, practice is filled.
  (Color?, BorderSide, Color) _look(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return switch ((isToday, practiced)) {
      (true, true) => (scheme.primary, BorderSide.none, scheme.onPrimary),
      (true, false) => (
        null,
        BorderSide(color: scheme.primary, width: 2),
        scheme.onSurface,
      ),
      (false, true) => (
        scheme.primaryContainer,
        BorderSide.none,
        scheme.onPrimaryContainer,
      ),
      (false, false) => (
        null,
        BorderSide(color: AppPalette.of(context).outline),
        scheme.onSurfaceVariant,
      ),
    };
  }

  String get _label {
    final day = isToday ? 'Сегодня, ${dayAndMonth(date)}' : dayAndMonth(date);

    return '$day, ${practiced ? 'были занятия' : 'занятий не было'}';
  }
}

/// A day still ahead: only its date, faint, without a border; screen
/// readers skip it.
class _FutureCell extends StatelessWidget {
  const new(this.date);

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 32,
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ),
      ),
    );
  }
}

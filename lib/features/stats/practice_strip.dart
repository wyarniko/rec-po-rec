import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/features/stats/russian_dates.dart';

/// The last [dayCount] days ending today, a week per row under the names of
/// the weekdays: days with practice are filled, today is marked.
class PracticeStrip extends StatelessWidget {
  const new({required this.practiceDays, required this.now, super.key});

  static const dayCount = 14;

  static const _perRow = 7;

  /// Local day numbers with practice.
  final Set<int> practiceDays;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final dates = [
      for (var back = dayCount - 1; back >= 0; back--)
        startOfLocalDay(now, plusDays: -back),
    ];

    return Column(
      spacing: 6,
      children: [
        _WeekdayRow(dates.take(_perRow).toList()),
        for (var start = 0; start < dayCount; start += _perRow)
          _DaysRow(
            dates: dates.sublist(start, start + _perRow),
            practiceDays: practiceDays,
            today: localDayNumber(now),
          ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const new(this.dates);

  final List<DateTime> dates;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (final date in dates)
            Expanded(
              child: Text(
                weekdayShort(date),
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
            child: _DayCell(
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

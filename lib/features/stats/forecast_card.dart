import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/learning/review_forecast.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/russian_dates.dart';
import 'package:rec_po_rec/features/stats/stats_card_title.dart';

/// «Повторения на неделю»: cards coming to review on each of the next
/// days as columns; today, overdue cards included, comes first.
class ForecastCard extends StatelessWidget {
  const new({required this.forecast, required this.now, super.key});

  final ReviewForecast forecast;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final total = forecast.total;
    final labels = _dayLabels();

    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          StatsCardTitle(
            'Повторения на неделю',
            trailing: Text(
              countText(total, 'карточка', 'карточки', 'карточек'),
            ),
          ),
          Semantics(
            container: true,
            label: _summary(labels),
            excludeSemantics: true,
            child: _Columns(counts: forecast.perDay, labels: labels),
          ),
        ],
      ),
    );
  }

  /// «Сег.», then the weekday of each next day.
  List<String> _dayLabels() => [
    for (var day = 0; day < forecast.perDay.length; day++)
      if (day == 0)
        'Сег.'
      else
        weekdayShort(startOfLocalDay(now, plusDays: day)),
  ];

  /// «Сегодня 14, Вс 9, …» for screen readers.
  String _summary(List<String> labels) => [
    for (final (day, count) in forecast.perDay.indexed)
      '${day == 0 ? 'Сегодня' : labels[day]} $count',
  ].join(', ');
}

class _Columns extends StatelessWidget {
  const new({required this.counts, required this.labels});

  static const double _maxHeight = 64;

  final List<int> counts;

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final highest = max(1, counts.fold(0, max));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            for (final (day, count) in counts.indexed)
              Expanded(
                child: _Column(
                  count: count,
                  height: _maxHeight * count / highest,
                  isToday: day == 0,
                ),
              ),
          ],
        ),
        const Divider(),
        const SizedBox(height: 6),
        _DayLabels(labels),
      ],
    );
  }
}

class _DayLabels extends StatelessWidget {
  const new(this.labels);

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      spacing: 10,
      children: [
        for (final (day, label) in labels.indexed)
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: day == 0 ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const new({required this.count, required this.height, required this.isToday});

  final int count;

  final double height;

  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isToday
        ? scheme.primary
        : Color.lerp(scheme.primaryContainer, scheme.primary, 0.45)!;

    return Column(
      spacing: 2,
      children: [
        Text(
          '$count',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
        SizedBox(
          height: height,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

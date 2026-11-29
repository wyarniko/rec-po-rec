import 'dart:math';

import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/russian_dates.dart';

/// «через 25 минут», «через 3 часа», «через 2 дня»: when something comes,
/// rounded to whole minutes, hours or days.
String timeUntilText(Duration duration) {
  final minutes = max(1, (duration.inSeconds / 60).ceil());
  if (minutes < 60) {
    return 'через ${countText(minutes, 'минуту', 'минуты', 'минут')}';
  }
  final hours = (minutes / 60).round();
  if (hours < 24) return 'через ${countText(hours, 'час', 'часа', 'часов')}';

  return 'через ${daysText((hours / 24).round())}';
}

/// «около 13:00», «завтра около 9:30» or «30 ноября»: the clock time of
/// [at] rounded to ten minutes, or its date when it is two or more days
/// after [now].
String aroundTimeText(DateTime at, DateTime now) {
  final local = at.toLocal();
  final rounded = DateTime(
    local.year,
    local.month,
    local.day,
    local.hour,
    (local.minute / 10).round() * 10,
  );
  final days = localDayNumber(rounded) - localDayNumber(now);
  final time = 'около ${rounded.hour}:${'${rounded.minute}'.padLeft(2, '0')}';

  return switch (days) {
    <= 0 => time,
    1 => 'завтра $time',
    _ => dayAndMonth(rounded),
  };
}

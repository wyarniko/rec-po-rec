import 'dart:math';

import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// How long until the next review, for «следующие слова появятся через …»:
/// «15 мин», «2 ч 40 мин», «3 дня».
String waitText(Duration wait) {
  final minutes = max(1, (wait.inSeconds / Duration.secondsPerMinute).ceil());
  if (minutes < Duration.minutesPerHour) return '$minutes мин';
  final hours = minutes ~/ Duration.minutesPerHour;
  if (hours >= Duration.hoursPerDay) {
    return countOf(hours ~/ Duration.hoursPerDay, dayForms);
  }
  final rest = minutes % Duration.minutesPerHour;

  return rest == 0 ? '$hours ч' : '$hours ч $rest мин';
}

/// When [at] comes, seen from [now]: «сегодня около 18:20» or «завтра около
/// 9:05»; `null` for later days, where the wait in days says enough.
String? clockText(DateTime at, {required DateTime now}) {
  final days = localDayNumber(at) - localDayNumber(now);
  final local = at.toLocal();
  final time = '${local.hour}:${local.minute.toString().padLeft(2, '0')}';

  return switch (days) {
    0 => 'сегодня около $time',
    1 => 'завтра около $time',
    _ => null,
  };
}

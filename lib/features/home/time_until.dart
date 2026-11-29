import 'dart:math';

import 'package:rec_po_rec/features/shell/russian_plural.dart';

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

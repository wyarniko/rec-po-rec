import 'dart:math' as math;

import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// When a word on review comes back, in words: «Следующее повторение через
/// 3 часа».
abstract final class ReviewTime {
  /// «Следующее повторение через …», or «Пора повторить» when [dueAt] has
  /// come by [now].
  static String nextReview(DateTime dueAt, DateTime now) {
    final left = dueAt.difference(now);
    if (left <= Duration.zero) return 'Пора повторить';

    return 'Следующее повторение через ${span(left)}';
  }

  /// «30 минут», «3 часа», «5 дней»: minutes under an hour, hours under a
  /// day, days after that.
  static String span(Duration left) {
    if (left.inMinutes < 60) {
      return _count(math.max(1, left.inMinutes), 'минуту', 'минуты', 'минут');
    }
    if (left.inHours < 24) return _count(left.inHours, 'час', 'часа', 'часов');

    return _count((left.inHours / 24).round(), 'день', 'дня', 'дней');
  }

  static String _count(int count, String one, String few, String many) =>
      '$count ${RussianPlural.of(count, one, few, many)}';
}

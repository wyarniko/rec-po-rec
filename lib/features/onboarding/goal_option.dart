import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// A daily goal offered on onboarding and in the settings.
@immutable
class GoalOption {
  const new(this.goal, this.title);

  /// Offered goals; 10 is the default.
  static const all = [
    GoalOption(5, 'Спокойно'),
    GoalOption(10, 'Обычный темп'),
    GoalOption(15, 'Интенсивно'),
    GoalOption(20, 'С запасом'),
  ];

  /// New words a day.
  final int goal;

  final String title;

  /// How long the whole dictionary of [words] takes at this goal: «300 слов
  /// — примерно за месяц». `null` for an empty dictionary.
  String? pace(int words) {
    if (words <= 0) return null;
    final days = (words / goal).ceil();

    return '${wordsText(words)} — примерно за ${_duration(days)}';
  }

  /// Days as days under two weeks, weeks under four, months after.
  static String _duration(int days) {
    if (days < 14) return daysText(days);
    if (days < 28) {
      return countText((days / 7).round(), 'неделю', 'недели', 'недель');
    }

    return countText((days / 30).round(), 'месяц', 'месяца', 'месяцев');
  }
}

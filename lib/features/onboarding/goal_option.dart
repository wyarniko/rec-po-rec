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

  /// «70 слов в неделю»: the goal over a week; it reads the same for every
  /// size of the dictionary.
  String get perWeek => '${wordsText(goal * DateTime.daysPerWeek)} в неделю';

  /// «В словаре пока 18 слов: при цели 10 их хватит на 2 дня.» when the
  /// dictionary of [words] runs out within a week at this goal; `null`
  /// otherwise.
  String? shortDictionaryNote(int words) {
    if (words <= 0 || words >= goal * DateTime.daysPerWeek) return null;
    final days = (words / goal).ceil();

    return 'В словаре пока ${wordsText(words)}: при цели $goal '
        '${plural(words, 'его', 'их', 'их')} хватит на ${daysText(days)}.';
  }
}

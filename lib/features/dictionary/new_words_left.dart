import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// How long the new words of the chosen categories last, in words.
abstract final class NewWordsLeft {
  /// Days [newWords] last with [goal] new words a day.
  static int days(int newWords, int goal) =>
      goal <= 0 ? 0 : (newWords / goal).ceil();

  /// «19 новых слов».
  static String count(int newWords) =>
      '$newWords '
      '${RussianPlural.of(newWords, 'новое слово', 'новых слова', 'новых слов')}';

  /// «2 дня».
  static String daysText(int newWords, int goal) {
    final left = days(newWords, goal);

    return '$left ${RussianPlural.of(left, 'день', 'дня', 'дней')}';
  }

  /// The note under «Учу сейчас».
  static String note(int newWords, int goal) => newWords == 0
      ? 'Новых слов в этих категориях не осталось. Добавьте ещё одну, '
            'чтобы учить дальше.'
      : 'В этих категориях осталось ${count(newWords)} — при цели '
            '$goal в день хватит на ${daysText(newWords, goal)}.';
}

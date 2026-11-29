/// Russian plural forms of counted nouns: «1 слово», «2 слова», «5 слов».
abstract final class RussianPlural {
  /// The form of a noun that goes with [count]: [one] for 1, 21, 31…,
  /// [few] for 2–4, 22–24…, [many] for the rest, 11–14 included.
  static String of(int count, String one, String few, String many) {
    final units = count % 10;
    if (count % 100 ~/ 10 == 1 || units == 0 || units > 4) return many;

    return units == 1 ? one : few;
  }

  /// «1 слово», «2 слова», «5 слов».
  static String words(int count) =>
      '$count ${of(count, 'слово', 'слова', 'слов')}';

  /// «1 категория», «2 категории», «5 категорий».
  static String categories(int count) =>
      '$count ${of(count, 'категория', 'категории', 'категорий')}';
}

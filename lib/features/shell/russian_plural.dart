/// Russian plural forms for numbers in the interface.
library;

/// Form index (one, few, many) by the last digit of a number.
const _formByLastDigit = [2, 0, 1, 1, 1, 2, 2, 2, 2, 2];

/// The form of a word that agrees with [count]: [one] for 1, 21, 101…,
/// [few] for 2–4, 22–24…, [many] for 0, 5–20, 25–30…
///
/// `plural(3, 'слово', 'слова', 'слов')` is `слова`.
String plural(int count, String one, String few, String many) {
  final rest = count.abs() % 100;
  final form = rest ~/ 10 == 1 ? 2 : _formByLastDigit[rest % 10];

  return [one, few, many][form];
}

/// [count] followed by the agreeing form: `5 слов`.
String countText(int count, String one, String few, String many) =>
    '$count ${plural(count, one, few, many)}';

/// `1 слово`, `3 слова`, `5 слов`.
String wordsText(int count) => countText(count, 'слово', 'слова', 'слов');

/// `1 день`, `3 дня`, `5 дней`.
String daysText(int count) => countText(count, 'день', 'дня', 'дней');

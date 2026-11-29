/// Russian forms of a noun after a number: «1 слово», «2 слова», «5 слов».
typedef PluralForms = (String one, String few, String many);

const wordForms = ('слово', 'слова', 'слов');

const dayForms = ('день', 'дня', 'дней');

const reviewForms = ('повторение', 'повторения', 'повторений');

const attemptForms = ('попытка', 'попытки', 'попыток');

/// The form of a noun that goes after [count].
String pluralOf(int count, PluralForms forms) {
  final lastTwo = count.abs() % 100;
  final last = lastTwo % 10;
  if (lastTwo ~/ 10 == 1 || last >= 5 || last == 0) return forms.$3;

  return last == 1 ? forms.$1 : forms.$2;
}

/// [count] followed by the noun in the right form: «5 слов».
String countOf(int count, PluralForms forms) =>
    '$count ${pluralOf(count, forms)}';

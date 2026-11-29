import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_checker.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// What the "?" button puts into the input field: the next letter of the
/// right answer. See `docs/product/learning.md`.
@immutable
class LetterHint {
  const new({required this.text, required this.letter});

  /// The new content of the input field: the beginning of the answer that the
  /// input already matched, spelled correctly, and one more letter.
  final String text;

  /// The added letter. `lj`, `nj` and `dž` are one letter.
  final String letter;

  static final _whitespace = RegExp(r'\s+');

  /// The hint for [attempt], or `null` when the input already holds the whole
  /// answer.
  ///
  /// The input matches letter by letter, ignoring case; for a Serbian answer
  /// in Latin, letters typed without diacritics match unless the check is
  /// strict. Whatever follows the first mismatch is dropped. Punctuation of
  /// the answer is left out, as the check ignores it. A Serbian hint comes in
  /// the script of the input, or in [fallback] while no letter is typed. For
  /// a translation, the meaning that the input matches furthest is used; a
  /// [AnswerAttempt.wholeTranslation] is one meaning.
  static LetterHint? next(
    AnswerAttempt attempt, {
    InputScript fallback = InputScript.latin,
  }) {
    final input = attempt.input.trimLeft().replaceAll(_whitespace, ' ');

    return switch (attempt.target) {
      AnswerTarget.serbian => _serbianHint(attempt, input, fallback),
      AnswerTarget.translation => _translationHint(attempt, input),
    };
  }

  static LetterHint? _serbianHint(
    AnswerAttempt attempt,
    String input,
    InputScript fallback,
  ) {
    final detected = detectInputScript(input);
    final script = detected == InputScript.unknown ? fallback : detected;
    final latin = Transliterator.letters(
      TextNormalizer.withoutPunctuation(attempt.expected),
    );
    final typed = input.toLowerCase();
    if (script == InputScript.cyrillic) {
      final cyrillic = latin.map(Transliterator.toCyrillic).toList();

      return _hint(cyrillic, _matched(cyrillic, typed, _exact));
    }

    return _hint(
      latin,
      _matched(latin, typed, attempt.strict ? _exact : _lenient),
    );
  }

  static LetterHint? _translationHint(AnswerAttempt attempt, String input) {
    final typed = _russian(input);
    final expected = attempt.expected;
    final meanings = attempt.wholeTranslation
        ? [expected]
        : TextNormalizer.meanings(expected);
    var best = (letters: const <String>[], matched: -1);
    for (final meaning in meanings) {
      final letters = TextNormalizer.withoutPunctuation(meaning).split('');
      final matched = _matched(letters, typed, _russianSpelling);
      if (matched > best.matched) best = (letters: letters, matched: matched);
    }

    return best.matched < 0 ? null : _hint(best.letters, best.matched);
  }

  static LetterHint? _hint(List<String> letters, int matched) =>
      matched < letters.length
      ? LetterHint(
          text: letters.take(matched + 1).join(),
          letter: letters[matched],
        )
      : null;

  /// How many [letters] from the start [typed] spells, consuming it.
  static int _matched(
    List<String> letters,
    String typed,
    List<String> Function(String letter) spellings,
  ) {
    var position = 0;
    var count = 0;
    while (count < letters.length && position < typed.length) {
      final spelling = spellings(letters[count])
          .where((candidate) => typed.startsWith(candidate, position))
          .firstOrNull;
      if (spelling == null) break;
      position += spelling.length;
      count += 1;
    }

    return count;
  }

  static List<String> _exact(String letter) => [letter.toLowerCase()];

  static List<String> _lenient(String letter) {
    final lower = letter.toLowerCase();

    return [lower, ...AnswerChecker.spellingsWithoutDiacritics(lower)];
  }

  static List<String> _russianSpelling(String letter) => [_russian(letter)];

  static String _russian(String text) =>
      text.toLowerCase().replaceAll('ё', 'е');

  @override
  bool operator ==(Object other) =>
      other is LetterHint && other.text == text && other.letter == letter;

  @override
  int get hashCode => Object.hash(text, letter);

  @override
  String toString() => 'LetterHint($text, $letter)';
}

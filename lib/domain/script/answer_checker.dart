import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Checks a typed answer. See `docs/product/dictionary.md#ввод-ответа`.
///
/// Case, spaces at the ends, repeated spaces inside and punctuation
/// (`. , ! ? ; : …` and quotes) never matter: `hvala lepo` is
/// `Hvala lepo!`.
///
/// - A Serbian answer is accepted in either script. Latin without diacritics
///   counts unless the check is strict: `c` for `č` or `ć`, `s` for `š`,
///   `z` for `ž`, `dj` or `d` for `đ`, and so `dz` for `dž`. Cyrillic has no
///   such leniency: `й` is not `ј`, `нь` is not `њ`.
/// - A translation is accepted when it names one of the meanings listed
///   through commas, or several of them; `ё` is read as `е`. The translation
///   of a phrase ([AnswerAttempt.wholeTranslation]) is one meaning, commas
///   and all.
abstract final class AnswerChecker {
  static const _withoutDiacritics = {
    'č': ['c'], 'ć': ['c'], 'š': ['s'], 'ž': ['z'], //
    'đ': ['dj', 'd'], 'dž': ['dz'],
  };

  static AnswerCheck check(AnswerAttempt attempt) {
    final verdict = switch (attempt.target) {
      AnswerTarget.serbian => _serbianVerdict(attempt),
      AnswerTarget.translation => _translationVerdict(attempt),
    };

    return AnswerCheck(
      verdict: verdict,
      correctSpelling: TextNormalizer.squeeze(attempt.expected),
    );
  }

  /// Spellings accepted without diacritics for a lower-case Latin [letter]
  /// (one of [Transliterator.letters]); empty for letters without
  /// diacritics.
  static List<String> spellingsWithoutDiacritics(String letter) =>
      _withoutDiacritics[letter] ?? const [];

  /// The meanings of a translation a typed one is compared with: the parts
  /// between commas, or the whole of it when [whole]; without punctuation,
  /// as [TextNormalizer.russian].
  static List<String> meanings(String translation, {required bool whole}) => [
    for (final meaning
        in whole ? [translation] : TextNormalizer.meanings(translation))
      if (TextNormalizer.withoutPunctuation(meaning).isNotEmpty)
        TextNormalizer.russian(TextNormalizer.withoutPunctuation(meaning)),
  ];

  static String _comparable(String text) =>
      TextNormalizer.comparable(TextNormalizer.withoutPunctuation(text));

  static AnswerVerdict _serbianVerdict(AnswerAttempt attempt) {
    final input = _comparable(attempt.input);
    final expected = _comparable(attempt.expected);
    if (input.isEmpty) return AnswerVerdict.wrong;

    return Transliterator.isCyrillic(input)
        ? _cyrillicVerdict(input, expected)
        : _latinVerdict(input, expected, strict: attempt.strict);
  }

  /// Compares in Cyrillic, so that `нј` is not taken for `њ`.
  static AnswerVerdict _cyrillicVerdict(String input, String expected) =>
      Transliterator.toCyrillic(input) == Transliterator.toCyrillic(expected)
      ? AnswerVerdict.correct
      : AnswerVerdict.wrong;

  static AnswerVerdict _latinVerdict(
    String input,
    String expected, {
    required bool strict,
  }) {
    if (input == expected) return AnswerVerdict.correct;
    if (strict || !_lenientPattern(expected).hasMatch(input)) {
      return AnswerVerdict.wrong;
    }

    return AnswerVerdict.correctWithoutDiacritics;
  }

  static RegExp _lenientPattern(String expected) {
    final letters = Transliterator.letters(expected).map(_letterPattern);

    return RegExp('^${letters.join()}\$');
  }

  static String _letterPattern(String letter) {
    final spellings = [letter, ...spellingsWithoutDiacritics(letter)];

    return '(?:${spellings.map(RegExp.escape).join('|')})';
  }

  static AnswerVerdict _translationVerdict(AnswerAttempt attempt) {
    final whole = attempt.wholeTranslation;
    final expected = meanings(attempt.expected, whole: whole).toSet();
    final named = meanings(attempt.input, whole: whole);
    final accepted = named.isNotEmpty && named.every(expected.contains);

    return accepted ? AnswerVerdict.correct : AnswerVerdict.wrong;
  }
}

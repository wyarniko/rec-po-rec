import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Checks a typed answer. See `docs/product/dictionary.md#ввод-ответа`.
///
/// Case, spaces at the ends and repeated spaces inside never matter.
///
/// - A Serbian answer is accepted in either script. Latin without diacritics
///   counts unless the check is strict: `c` for `č` or `ć`, `s` for `š`,
///   `z` for `ž`, `dj` or `d` for `đ`, and so `dz` for `dž`. Cyrillic has no
///   such leniency: `й` is not `ј`, `нь` is not `њ`.
/// - A translation is accepted when it names one of the meanings listed
///   through commas, or several of them; `ё` is read as `е`.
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

  static AnswerVerdict _serbianVerdict(AnswerAttempt attempt) {
    final input = TextNormalizer.comparable(attempt.input);
    final expected = TextNormalizer.comparable(attempt.expected);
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
    final meanings = TextNormalizer.meanings(attempt.expected)
        .map(TextNormalizer.russian)
        .toSet();
    final named = TextNormalizer.meanings(attempt.input)
        .map(TextNormalizer.russian);
    final accepted = named.isNotEmpty && named.every(meanings.contains);

    return accepted ? AnswerVerdict.correct : AnswerVerdict.wrong;
  }
}

import 'package:flutter/foundation.dart';

/// What a person typed in answer to a card, with what the card expects.
@immutable
class AnswerAttempt {
  const new({
    required this.input,
    required this.expected,
    required this.target,
    this.strict = false,
  });

  /// The text in the input field.
  final String input;

  /// Dictionary form in Latin script for [AnswerTarget.serbian]; the
  /// translation, meanings separated by commas, for
  /// [AnswerTarget.translation].
  final String expected;

  final AnswerTarget target;

  /// "Строгая проверка": Latin without diacritics is not accepted.
  final bool strict;
}

/// What the person types in answer.
enum AnswerTarget {
  /// The Serbian word, in either script (production).
  serbian,

  /// The Russian translation (recognition).
  translation,
}

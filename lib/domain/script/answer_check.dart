import 'package:flutter/foundation.dart';

/// The result of checking a typed answer.
@immutable
class AnswerCheck {
  const new({required this.verdict, required this.correctSpelling});

  final AnswerVerdict verdict;

  /// How the answer is written: the dictionary form in Latin script (the card
  /// shows it in the chosen script) or the whole translation.
  final String correctSpelling;

  /// The answer counts as right, with or without diacritics.
  bool get isAccepted => verdict != AnswerVerdict.wrong;

  @override
  bool operator ==(Object other) =>
      other is AnswerCheck &&
      other.verdict == verdict &&
      other.correctSpelling == correctSpelling;

  @override
  int get hashCode => Object.hash(verdict, correctSpelling);

  @override
  String toString() => 'AnswerCheck(${verdict.name}, $correctSpelling)';
}

/// How a typed answer compares with the expected one.
enum AnswerVerdict {
  correct,

  /// Latin typed without diacritics (`c` for `č`); the card shows the
  /// correct spelling.
  correctWithoutDiacritics,

  wrong,
}

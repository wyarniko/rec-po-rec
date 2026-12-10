import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// The card on screen in a session tab.
@immutable
class SessionCard {
  const new({
    required this.word,
    required this.direction,
    required this.phase,
    this.reviewNumber = 0,
    this.requiresRevealBeforeKnown = false,
    this.form,
  });

  final Word word;

  /// Side shown first: [Direction.recognition] shows the Serbian word,
  /// [Direction.production] the translation. On selection it is the
  /// language chosen in settings.
  final Direction direction;

  final LearningPhase phase;

  /// Number of the review being answered; 0 outside review.
  final int reviewNumber;

  /// A false friend on selection: «уже знаю» counts only after the
  /// translation was revealed, so the screen ignores that swipe until then.
  final bool requiresRevealBeforeKnown;

  /// The form drilled by a form card; `null` for a word card. Its [word] is
  /// the word of the form, its [direction] [Direction.production].
  final FormCard? form;

  /// The card in learning and review. On selection the answer applies to
  /// the whole word, and this is only the side shown.
  CardKey get key => form?.key ?? CardKey(word.id, direction);

  /// The sentence of a form card: every review shows the next one.
  FormSentence? get formSentence => form?.sentenceFor(reviewNumber);

  (Word, Direction, LearningPhase, int, bool, FormCard?) get _fields =>
      (word, direction, phase, reviewNumber, requiresRevealBeforeKnown, form);

  @override
  bool operator ==(Object other) =>
      other is SessionCard && other._fields == _fields;

  @override
  int get hashCode => _fields.hashCode;

  @override
  String toString() =>
      'SessionCard(${form == null ? word.id : form.toString()}, '
      '${direction.name}, ${phase.name}, #$reviewNumber)';
}

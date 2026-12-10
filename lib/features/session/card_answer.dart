import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';

/// How the card on screen is being answered: the way chosen
/// (`AnswerMode`), whether it is revealed, typed attempts and the option
/// picked. Every change returns a new answer; a fresh card starts from
/// `const CardAnswer()`.
///
/// The swipe grades the card, not the check: a wrong answer only marks the
/// revealed card ([isWrong]) (`docs/product/learning.md`, «Заучивание»).
@immutable
class CardAnswer {
  const new({
    this.mode,
    this.revealed = false,
    this.wrongAttempts = 0,
    this.typed,
    this.verdict,
    this.options = const [],
    this.chosen,
    this.formOptions = const [],
    this.chosenForm,
    this.chosenCorrect = false,
    this.blocked = false,
  });

  /// Typed attempts before the card reveals itself.
  static const maxAttempts = 3;

  /// The way of answering chosen; `null` until one is chosen.
  final AnswerMode? mode;

  /// The whole card is open: translation, examples, forms.
  final bool revealed;

  /// Typed answers that did not pass the check.
  final int wrongAttempts;

  /// The last typed answer that was checked.
  final String? typed;

  /// Verdict on [typed].
  final AnswerVerdict? verdict;

  /// Options of «Варианты» of a word card, with the right one among them.
  final List<Word> options;

  /// The option picked on a word card.
  final Word? chosen;

  /// Options of «Варианты» of a form card: forms of its word, the right one
  /// among them.
  final List<String> formOptions;

  /// The form picked on a form card.
  final String? chosenForm;

  /// The option picked is right.
  final bool chosenCorrect;

  /// A «знаю» swipe of a false friend was refused before the reveal: the
  /// line under the grade buttons says what to do.
  final bool blocked;

  /// The input field is open: swipes do nothing.
  bool get isTyping => mode == AnswerMode.typing && !revealed;

  /// An option was picked, on a word card or a form card.
  bool get hasChosen => chosen != null || chosenForm != null;

  /// The answer given was wrong: the revealed card shows it and suggests
  /// «не знаю».
  bool get isWrong {
    if (hasChosen) return !chosenCorrect;

    return verdict == AnswerVerdict.wrong;
  }

  /// An answer was typed or picked: the open card shows it.
  bool get hasGiven => typed != null || hasChosen;

  /// Options are on screen.
  bool get isChoosing => mode == AnswerMode.choices && !revealed;

  /// The card is opened at once: a tap on selection or «Показать».
  CardAnswer reveal() => _copy(revealed: true);

  /// Another way of answering is chosen; «Показать» reveals the card,
  /// «Варианты» shows [choices] of a word card or [formChoices] of a form
  /// card.
  CardAnswer withMode(
    AnswerMode next, {
    List<Word> choices = const [],
    List<String> formChoices = const [],
  }) {
    final changed = CardAnswer(
      mode: next,
      wrongAttempts: wrongAttempts,
      typed: typed,
      verdict: verdict,
      options: choices.isEmpty ? options : choices,
      formOptions: formChoices.isEmpty ? formOptions : formChoices,
      blocked: blocked,
    );

    return next == AnswerMode.reveal ? changed.reveal() : changed;
  }

  /// A typed answer was checked: a right one reveals the card, the third
  /// wrong one too.
  CardAnswer afterTyping(String input, AnswerVerdict result) {
    final wrong = result == AnswerVerdict.wrong;
    final attempts = wrong ? wrongAttempts + 1 : wrongAttempts;

    return CardAnswer(
      mode: mode,
      revealed: !wrong || attempts >= maxAttempts,
      wrongAttempts: attempts,
      typed: input,
      verdict: result,
      options: options,
      formOptions: formOptions,
      blocked: blocked,
    );
  }

  /// An option was picked: the card reveals itself.
  CardAnswer afterChoice(Word option, {required bool correct}) =>
      _copy(revealed: true, chosen: option, chosenCorrect: correct);

  /// A form was picked on a form card: the card reveals itself.
  CardAnswer afterFormChoice(String form, {required bool correct}) =>
      _copy(revealed: true, chosenForm: form, chosenCorrect: correct);

  /// A «знаю» swipe was refused.
  CardAnswer refused() => _copy(blocked: true);

  CardAnswer _copy({
    bool? revealed,
    Word? chosen,
    String? chosenForm,
    bool? chosenCorrect,
    bool? blocked,
  }) => CardAnswer(
    mode: mode,
    revealed: revealed ?? this.revealed,
    wrongAttempts: wrongAttempts,
    typed: typed,
    verdict: verdict,
    options: options,
    chosen: chosen ?? this.chosen,
    formOptions: formOptions,
    chosenForm: chosenForm ?? this.chosenForm,
    chosenCorrect: chosenCorrect ?? this.chosenCorrect,
    blocked: blocked ?? this.blocked,
  );
}

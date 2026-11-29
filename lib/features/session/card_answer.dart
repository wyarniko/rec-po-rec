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

  /// Options of «Варианты», with the right one among them.
  final List<Word> options;

  /// The option picked.
  final Word? chosen;

  /// [chosen] is the right word.
  final bool chosenCorrect;

  /// A «знаю» swipe of a false friend was refused before the reveal: the
  /// line under the grade buttons says what to do.
  final bool blocked;

  /// The input field is open: swipes do nothing.
  bool get isTyping => mode == AnswerMode.typing && !revealed;

  /// The answer given was wrong: the revealed card shows it and suggests
  /// «не знаю».
  bool get isWrong {
    if (chosen != null) return !chosenCorrect;

    return verdict == AnswerVerdict.wrong;
  }

  /// An answer was typed or picked: the open card shows it.
  bool get hasGiven => typed != null || chosen != null;

  /// [options] are on screen.
  bool get isChoosing => mode == AnswerMode.choices && !revealed;

  /// The card is opened at once: a tap on selection or «Показать».
  CardAnswer reveal() => CardAnswer(
    mode: mode,
    revealed: true,
    wrongAttempts: wrongAttempts,
    typed: typed,
    verdict: verdict,
    options: options,
    chosen: chosen,
    chosenCorrect: chosenCorrect,
    blocked: blocked,
  );

  /// Another way of answering is chosen; «Показать» reveals the card,
  /// «Варианты» shows [choices].
  CardAnswer withMode(AnswerMode next, {List<Word> choices = const []}) {
    final changed = CardAnswer(
      mode: next,
      wrongAttempts: wrongAttempts,
      typed: typed,
      verdict: verdict,
      options: choices.isEmpty ? options : choices,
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
      blocked: blocked,
    );
  }

  /// An option was picked: the card reveals itself.
  CardAnswer afterChoice(Word option, {required bool correct}) => CardAnswer(
    mode: mode,
    revealed: true,
    wrongAttempts: wrongAttempts,
    typed: typed,
    verdict: verdict,
    options: options,
    chosen: option,
    chosenCorrect: correct,
    blocked: blocked,
  );

  /// A «знаю» swipe was refused.
  CardAnswer refused() => CardAnswer(
    mode: mode,
    revealed: revealed,
    wrongAttempts: wrongAttempts,
    typed: typed,
    verdict: verdict,
    options: options,
    chosen: chosen,
    chosenCorrect: chosenCorrect,
    blocked: true,
  );
}

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/domain/learning/answer_result.dart';
import 'package:rec_po_rec/domain/learning/choice_options.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_engine.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_request.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_checker.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/letter_hint.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// Id of the «Буквы» category: typed letters are always checked strictly,
/// or `c` would pass for `č`.
const lettersCategoryId = 'letters';

/// State of the session screen: the [SessionEngine] with its two tabs, the
/// way the card on screen is being answered ([answer]), undo, and the daily
/// goal and overload events.
///
/// Every swipe is saved through the [AppStore] without waiting for the
/// database; undo takes it back the same way.
class SessionController extends ChangeNotifier {
  factory({
    required AppStore store,
    required SessionMode mode,
    Random? random,
  }) {
    final source = random ?? Random();

    return SessionController._(store, source, _engineFor(store, mode, source));
  }

  new _(this.store, this._random, SessionEngine engine)
    : _engine = engine,
      _portionCards = engine.learningCardsLeft;

  static const config = SessionConfig();

  final AppStore store;

  final Random _random;

  final List<_Swipe> _history = [];

  SessionEngine _engine;

  Map<SessionTab, CardAnswer> _answers = const {};

  int _serial = 0;

  /// Cards of the portion being learned, for «N из M».
  int _portionCards;

  bool _goalReached = false;

  bool _overloadPending = false;

  SessionMode get mode => _engine.mode;

  SessionTab get tab => _engine.activeTab;

  /// The card on screen; `null` when the tab is empty.
  SessionCard? get card => _engine.current;

  /// How the card on screen is being answered.
  CardAnswer get answer => _answers[tab] ?? const CardAnswer();

  /// Changes whenever a card is shown afresh: after a swipe, undo or
  /// another tab.
  int get serial => _serial;

  NewWordsStage get newWordsStage => _engine.newWordsStage;

  bool get canUndo => _engine.canUndo;

  /// «Цель выполнена» is on screen.
  bool get goalReached => _goalReached;

  /// «Повторено N слов».
  int get recalledCount => _engine.recalledCount;

  int get reviewLeft => _engine.reviewLeft;

  /// Due cards left out of a «Новые слова» session.
  int get reviewsOutside =>
      mode == SessionMode.newWords ? store.dueCards().length : 0;

  /// Progress through the portion: words chosen on selection, or cards
  /// memorized in learning.
  ({int done, int total}) get portion {
    if (newWordsStage == NewWordsStage.learning) {
      final total = max(1, _portionCards);

      return (done: total - _engine.learningCardsLeft, total: total);
    }
    final done = _engine.portionWordCount;
    final reachable = min(config.portionSize, done + _engine.selectionLeft);

    return (done: done, total: max(1, max(done, reachable)));
  }

  /// What is typed in answer to the card on screen.
  AnswerTarget get target => card?.direction == Direction.recognition
      ? AnswerTarget.translation
      : AnswerTarget.serbian;

  /// Script of hints and special letters before the first typed letter.
  InputScript get defaultScript =>
      store.settings.script == ScriptMode.cyrillicOnly
      ? InputScript.cyrillic
      : InputScript.latin;

  int countOf(SessionTab of) => _engine.countOf(of);

  /// When the next card outside this session comes to review.
  DateTime? nextDueAt() => _engine.nextDueAt(store.now());

  void switchTab(SessionTab next) {
    if (next == tab) return;
    _engine.switchTab(next);
    _showAfresh();
  }

  /// A way of answering was chosen on the card.
  void chooseMode(AnswerMode next) {
    final current = card;
    if (current == null || answer.revealed) return;
    final choices = next == AnswerMode.choices && answer.options.isEmpty
        ? choiceOptions(
            correct: current.word,
            dictionary: store.catalog.words,
            random: _random,
          )
        : const <Word>[];
    _setAnswer(answer.withMode(next, choices: choices));
  }

  /// A tap on the selection card opens it.
  void reveal() {
    if (card != null && !answer.revealed) _setAnswer(answer.reveal());
  }

  /// Checks [input] typed in answer; an empty one is not counted.
  void submitTyped(String input) {
    final current = card;
    if (current == null || input.trim().isEmpty || !answer.isTyping) return;
    final check = AnswerChecker.check(_attempt(current, input));
    _setAnswer(answer.afterTyping(input.trim(), check.verdict));
  }

  /// Content of the input field after «?»: [input] with the next letter of
  /// the answer, or `null` when it is complete.
  String? hint(String input) {
    final current = card;
    if (current == null) return null;

    return LetterHint.next(
      _attempt(current, input),
      fallback: defaultScript,
    )?.text;
  }

  void choose(Word option) {
    final current = card;
    if (current == null || answer.revealed) return;
    _setAnswer(answer.afterChoice(option, correct: option == current.word));
  }

  /// Whether the swipe meaning [knew] counts now: a false friend is not
  /// dismissed on selection before it is revealed.
  bool allows({required bool knew}) =>
      !knew || !(card?.requiresRevealBeforeKnown ?? false) || answer.revealed;

  /// A refused swipe, for the short explanation under the card.
  void refuse() => _setAnswer(answer.refused());

  /// Answers the card on screen and saves the swipe.
  void swiped({required bool knew}) {
    final current = card;
    if (current == null) return;
    final answered = tab;
    final before = (stage: newWordsStage, left: _engine.learningCardsLeft);
    final goalPending = _goalPending(current, knew: knew);
    _history.add((
      tab: answered,
      knew: knew,
      answer: answer,
      portionCards: _portionCards,
    ));
    final result = _engine.answer(knew: knew, now: store.now());
    _save(store.applyAnswer(result));
    _trackPortion(before, consumed: knew && current.phase.isLearning);
    _checkGoal(result, goalPending: goalPending);
    _answers = {..._answers}..remove(answered);
    _showAfresh();
  }

  /// Takes back the last swipe; returns its meaning, or `null` when there
  /// is nothing to undo.
  bool? undo() {
    if (_history.isEmpty) return null;
    final undone = _engine.undo();
    if (undone == null) return null;
    final swipe = _history.removeLast();
    _save(store.applyUndo(undone));
    _answers = {..._answers, swipe.tab: swipe.answer};
    _portionCards = swipe.portionCards;
    _goalReached = false;
    _showAfresh();

    return swipe.knew;
  }

  /// «Ещё 5» on «Цель выполнена».
  void continueAfterGoal() {
    store.addExtraPortion();
    _goalReached = false;
    notifyListeners();
  }

  /// Whether the overload warning is due; it is due once.
  bool takeOverloadWarning() {
    final pending = _overloadPending;
    _overloadPending = false;

    return pending;
  }

  /// «Взять новые слова»: the new words tab, loaded when this session took
  /// none.
  void takeNewWords() => mode == SessionMode.review
      ? _restart(SessionMode.mixed, SessionTab.newWords)
      : switchTab(SessionTab.newWords);

  /// «Начать повторение» in a session of new words only.
  void takeReviews() => mode == SessionMode.newWords
      ? _restart(SessionMode.mixed, SessionTab.review)
      : switchTab(SessionTab.review);

  /// New words again after the chosen categories changed.
  void reloadNewWords() => _restart(
    mode == SessionMode.review ? SessionMode.mixed : mode,
    SessionTab.newWords,
  );

  AnswerAttempt _attempt(SessionCard current, String input) {
    final word = current.word;
    final serbian = target == AnswerTarget.serbian;

    return AnswerAttempt(
      input: input,
      expected: serbian ? word.serbian : word.translation,
      target: target,
      strict:
          store.settings.strictCheck ||
          word.categoryIds.contains(lettersCategoryId),
    );
  }

  /// Whether a «запомнил» now may reach the daily target.
  bool _goalPending(SessionCard current, {required bool knew}) =>
      knew &&
      current.phase.isLearning &&
      !_goalReached &&
      !store.dailyProgress().targetReached;

  void _checkGoal(AnswerResult result, {required bool goalPending}) {
    final memorized = result.log.any((entry) => entry.memorized);
    if (!memorized) return;
    if (goalPending && store.dailyProgress().targetReached) {
      _goalReached = true;
    }
    if (store.takeOverloadWarning()) _overloadPending = true;
  }

  /// Notes the size of a portion when its learning starts.
  void _trackPortion(
    ({NewWordsStage stage, int left}) before, {
    required bool consumed,
  }) {
    final left = _engine.learningCardsLeft;
    if (newWordsStage != NewWordsStage.learning) {
      _portionCards = 0;
    } else if (before.stage != NewWordsStage.learning ||
        left > before.left - (consumed ? 1 : 0)) {
      _portionCards = left;
    }
  }

  void _restart(SessionMode next, SessionTab show) {
    _engine = _engineFor(store, next, _random)..switchTab(show);
    _history.clear();
    _answers = const {};
    _portionCards = _engine.learningCardsLeft;
    _showAfresh();
  }

  void _setAnswer(CardAnswer next) {
    _answers = {..._answers, tab: next};
    notifyListeners();
  }

  void _showAfresh() {
    _serial += 1;
    notifyListeners();
  }

  static SessionEngine _engineFor(
    AppStore store,
    SessionMode mode,
    Random random,
  ) {
    return SessionEngine(
      SessionRequest(
        mode: mode,
        settings: store.settings,
        newCandidates: store.newCandidates(),
        dueCards: store.dueCards(),
        words: {for (final word in store.catalog.words) word.id: word},
        progress: store.progress,
        random: random,
      ),
    );
  }

  /// The interface does not wait for the database; a failed write is
  /// reported like any other framework error.
  static void _save(Future<void> write) {
    unawaited(write.catchError(_reportSaveError));
  }

  static void _reportSaveError(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'session',
        context: ErrorDescription('while saving a swipe'),
      ),
    );
  }
}

extension on LearningPhase {
  bool get isLearning => this == LearningPhase.learning;
}

typedef _Swipe = ({
  SessionTab tab,
  bool knew,
  CardAnswer answer,
  int portionCards,
});

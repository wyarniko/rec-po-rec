import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' hide Category;
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/answer_result.dart';
import 'package:rec_po_rec/domain/learning/choice_options.dart';
import 'package:rec_po_rec/domain/learning/form_choice_options.dart';
import 'package:rec_po_rec/domain/learning/form_explanation.dart';
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_engine.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_request.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/domain/script/answer_checker.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/letter_hint.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// Id of the «Буквы» category: typed letters are always checked strictly,
/// or `c` would pass for `č`.
const String lettersCategoryId = Category.lettersId;

/// State of the session screen: the [SessionEngine] with its two tabs, the
/// way the card on screen is being answered ([answer]), undo, and the daily
/// goal and overload events.
///
/// In learning and review a card is graded only once it is open
/// ([allows]): the answer comes first. A closed card starts with the way of
/// answering chosen last ([AppSettings.answerMode]).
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
      _portionCards = engine.learningCardsLeft {
    _answers = {tab: _freshAnswer()};
  }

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

  /// The last swipe, which undo takes back; `null` when there is none.
  LastSwipe? get lastSwipe {
    final last = _history.lastOrNull;

    return last == null ? null : (card: last.card, knew: last.knew);
  }

  /// When the card on screen was answered last, for «прошло 3 ч».
  DateTime? get lastAnsweredAt {
    final current = card;

    return current == null
        ? null
        : _engine.progress[current.key]?.lastAnsweredAt;
  }

  /// The hint about swipes and grade buttons is due: the first card of the
  /// first session, until «Понятно».
  bool get showsGestureHint =>
      !store.settings.gestureHintShown && card != null && !_goalReached;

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

  /// Cards to review, in this session or left out of it: what «Новых слов
  /// нет» offers instead.
  int get reviewsWaiting => countOf(SessionTab.review) + reviewsOutside;

  /// Whether «Взять новые слова» finds words to select or learn.
  bool get canTakeNewWords {
    if (mode != SessionMode.review) return countOf(SessionTab.newWords) > 0;
    final newWords = _engineFor(store, SessionMode.newWords, _random);

    return newWords.countOf(SessionTab.newWords) > 0;
  }

  /// Progress through the portion: words chosen on selection, or cards
  /// memorized in learning.
  ({int done, int total}) get portion {
    if (newWordsStage == NewWordsStage.learning) {
      final total = max(1, _portionCards);

      return (done: total - _engine.learningCardsLeft, total: total);
    }
    final done = _engine.portionWordCount;
    final reachable = min(_engine.portionSize, done + _engine.selectionLeft);

    return (done: done, total: max(1, max(done, reachable)));
  }

  /// What the form of the form card on screen is; `null` for a word card.
  FormExplanation? get formExplanation => _explanationOf(card);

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

  /// The card shown after the one on screen if it is answered «знаю», for
  /// speech prepared ahead; `null` when there is none. The answer is tried
  /// on the engine and taken back.
  SessionCard? upcomingCard() {
    if (card == null) return null;
    _engine.answer(knew: true, now: store.now());
    final upcoming = _engine.current;
    final undone = _engine.undo();
    assert(undone != null, 'The tried answer is taken back');

    return upcoming;
  }

  /// When the next card outside this session comes to review.
  DateTime? nextDueAt() => _engine.nextDueAt(store.now());

  void switchTab(SessionTab next) {
    if (next == tab) return;
    _engine.switchTab(next);
    _showAfresh();
  }

  /// A way of answering was chosen on the card; the next closed card
  /// starts with it.
  void chooseMode(AnswerMode next) {
    final current = card;
    if (current == null || answer.revealed) return;
    _setAnswer(_inMode(answer, current, next));
    _rememberMode(next);
  }

  /// A tap on the selection card, or a swipe on a closed card, opens it.
  void reveal() {
    if (card != null && !answer.revealed) _setAnswer(answer.reveal());
  }

  /// Checks [input] typed in answer; an empty one is not counted.
  void submitTyped(String input) {
    final current = card;
    if (current == null || input.trim().isEmpty || !answer.isTyping) return;
    _setAnswer(answer.afterTyping(input.trim(), _verdict(current, input)));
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

  /// A form was picked on a form card; another right spelling of its cell
  /// counts as right.
  void chooseForm(String form) {
    final explanation = formExplanation;
    if (explanation == null || answer.revealed) return;
    _setAnswer(
      answer.afterFormChoice(form, correct: explanation.answers.contains(form)),
    );
  }

  /// Whether the card on screen can be graded: always on selection, once it
  /// is open in learning and review.
  bool get canGrade {
    final current = card;
    if (current == null) return false;

    return current.phase == LearningPhase.selection || answer.revealed;
  }

  /// Whether the grade meaning [knew] counts now. In learning and review
  /// the card is graded only once it is open; on selection a false friend
  /// is not dismissed before it is revealed.
  bool allows({required bool knew}) {
    final current = card;
    if (current == null || !canGrade) return false;

    return !knew || !current.requiresRevealBeforeKnown || answer.revealed;
  }

  /// A swipe that [allows] refused. A closed card in learning and review
  /// opens instead; a false friend on selection notes the refusal.
  void refuse() {
    final current = card;
    if (current == null) return;
    _setAnswer(
      current.phase == LearningPhase.selection
          ? answer.refused()
          : answer.reveal(),
    );
  }

  /// «Понятно» on the hint about swipes: it is not shown again.
  void dismissGestureHint() {
    _save(
      store.updateSettings(store.settings.copyWith(gestureHintShown: true)),
    );
    notifyListeners();
  }

  /// Answers the card on screen and saves the swipe.
  void swiped({required bool knew}) {
    final current = card;
    if (current == null) return;
    final answered = tab;
    final before = (stage: newWordsStage, left: _engine.learningCardsLeft);
    final goalPending = _goalPending(current, knew: knew);
    _history.add((
      tab: answered,
      card: current,
      knew: knew,
      answer: answer,
      portionCards: _portionCards,
    ));
    final result = _engine.answer(knew: knew, now: store.now());
    _save(store.applyAnswer(result));
    _trackPortion(before, consumed: knew && current.phase.isLearning);
    _checkGoal(result, goalPending: goalPending);
    _resizePortion();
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
    _resizePortion();
    _showAfresh();

    return swipe.knew;
  }

  /// «Ещё 5» on «Цель выполнена».
  void continueAfterGoal() {
    store.addExtraPortion();
    _goalReached = false;
    _resizePortion();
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

  /// How a card shown afresh is answered: selection starts closed; learning
  /// and review start with the way chosen last.
  CardAnswer _freshAnswer() {
    final current = card;
    final mode = store.settings.answerMode;
    if (current == null ||
        current.phase == LearningPhase.selection ||
        mode == AnswerMode.reveal) {
      return const CardAnswer();
    }

    return _inMode(const CardAnswer(), current, mode);
  }

  /// [from] answered the [next] way; «Варианты» draws options once.
  CardAnswer _inMode(CardAnswer from, SessionCard current, AnswerMode next) {
    if (next != AnswerMode.choices) return from.withMode(next);
    final explanation = _explanationOf(current);
    if (explanation != null) {
      return from.withMode(
        next,
        formChoices: from.formOptions.isNotEmpty
            ? const []
            : formChoiceOptions(
                card: current.form!,
                explanation: explanation,
                random: _random,
              ),
      );
    }

    return from.withMode(
      next,
      choices: from.options.isNotEmpty
          ? const []
          : choiceOptions(
              correct: current.word,
              dictionary: store.catalog.words,
              random: _random,
            ),
    );
  }

  /// A typed answer to a form card is right in any spelling of its cell.
  AnswerVerdict _verdict(SessionCard current, String input) {
    final explanation = _explanationOf(current);
    final expected = explanation?.answers ?? const <String?>[null];
    final verdicts = [
      for (final answer in expected)
        AnswerChecker.check(_attempt(current, input, expected: answer)).verdict,
    ];

    return verdicts.reduce(
      (best, next) => next.index < best.index ? next : best,
    );
  }

  static FormExplanation? _explanationOf(SessionCard? current) {
    final form = current?.form;
    final sentence = current?.formSentence;

    return form == null || sentence == null
        ? null
        : FormExplanation.of(form, sentence);
  }

  void _rememberMode(AnswerMode next) {
    final settings = store.settings;
    if (settings.answerMode == next) return;
    _save(store.updateSettings(settings.copyWith(answerMode: next)));
  }

  /// [input] against the card's answer, or against [expected] when given:
  /// a form card expects its form.
  AnswerAttempt _attempt(
    SessionCard current,
    String input, {
    String? expected,
  }) {
    final word = current.word;
    final serbian = target == AnswerTarget.serbian;
    final letter = word.categoryIds.contains(lettersCategoryId);

    return AnswerAttempt(
      input: input,
      expected:
          expected ??
          current.formSentence?.form ??
          (serbian ? word.serbian : word.translation),
      target: target,
      strict: store.settings.strictCheck || letter,
      // Letters and the user's own words have no part of speech either, but
      // list meanings through commas like other words.
      wholeTranslation: word.isPhrase && !word.isCustom && !letter,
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

  /// The next portion takes the words left to today's target.
  void _resizePortion() =>
      _engine.resizePortion(store.dailyProgress().portionSize);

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
    if (!_answers.containsKey(tab)) {
      _answers = {..._answers, tab: _freshAnswer()};
    }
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
        forms: store.formDeck(),
        config: SessionConfig(portionSize: store.dailyProgress().portionSize),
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
        context: ErrorDescription('while saving the session'),
      ),
    );
  }
}

/// A swipe that undo can take back: the card answered and its meaning.
typedef LastSwipe = ({SessionCard card, bool knew});

extension on LearningPhase {
  bool get isLearning => this == LearningPhase.learning;
}

typedef _Swipe = ({
  SessionTab tab,
  SessionCard card,
  bool knew,
  CardAnswer answer,
  int portionCards,
});

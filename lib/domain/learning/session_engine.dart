import 'dart:collection';
import 'dart:math';

import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/answer_result.dart';
import 'package:rec_po_rec/domain/learning/card_queue.dart';
import 'package:rec_po_rec/domain/learning/due_cards.dart' as due;
import 'package:rec_po_rec/domain/learning/new_words_stage.dart';
import 'package:rec_po_rec/domain/learning/new_words_tab.dart';
import 'package:rec_po_rec/domain/learning/review_tab.dart';
import 'package:rec_po_rec/domain/learning/scheduler.dart';
import 'package:rec_po_rec/domain/learning/scheduler_config.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_request.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/learning/undo_result.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// A study session: two tabs, «Новые слова» and «Повторение», each with
/// its own queue and its own card on screen (`docs/product/learning.md`,
/// «Сессия»).
///
/// The engine keeps the session in memory and storage-free: [answer]
/// returns the progress and log entries to save, [undo] what to take back.
///
/// «Новые слова» ([NewWordsStage]):
///
/// - selection, a word at a time: «уже знаю» (`knew: true`) makes the word
///   familiar, «начать учить» (`knew: false`) puts it into the portion;
/// - a portion takes the words left to the daily goal
///   ([SessionConfig.portionSize], see [resizePortion]); the verbs of an
///   aspect pair stay together;
///   when a portion is complete or new words run out, it is learned;
/// - learning: «запомнил» (`knew: true`) sends the card to review,
///   «показать ещё» (`knew: false`) brings it back after three other cards
///   or at the end; then the next portion is selected.
///
/// «Повторение»: «вспомнил» (`knew: true`) schedules the next review or
/// masters the card, «не вспомнил» (`knew: false`) shortens the interval
/// and sends the card to the end of the queue until it is recalled.
///
/// With both directions two cards of one word keep five other cards
/// between them when possible. In [SessionMode.mixed] the session opens on
/// review and moves to new words once nothing is left to review.
///
/// Form cards ([SessionRequest.forms], ADR 0004) skip selection: they are
/// learned in «Новые слова» after the words still learning, and reviewed
/// with the words. A new form card starts learning on its first answer.
class SessionEngine {
  factory(SessionRequest request) {
    final setup = _setupOf(request);
    final progress = {
      ...request.progress,
      ...request.forms.progress,
      for (final card in request.dueCards) card.key: card,
    };
    final review = _reviewTab(request, setup.words);

    return SessionEngine._(setup, progress, (
      active: _initialTab(request.mode, review),
      newWords: _newWordsTab(request, progress, setup.words),
      review: review,
    ));
  }

  new _(this._setup, this._progress, this._tabs);

  _Setup _setup;

  final Map<CardKey, CardProgress> _progress;

  final List<_Undo> _history = [];

  _Tabs _tabs;

  SessionMode get mode => _setup.mode;

  /// Words in a portion selected from now on.
  int get portionSize => _setup.config.portionSize;

  SessionTab get activeTab => _tabs.active;

  /// The card on screen in the active tab; `null` when the tab is empty.
  SessionCard? get current => cardOf(_tabs.active);

  NewWordsStage get newWordsStage => _tabs.newWords.stage;

  /// «Новых слов нет»: nothing to select or learn.
  bool get hasNoNewWords => newWordsStage == NewWordsStage.empty;

  /// «Повторять нечего»; see [nextDueAt].
  bool get hasNothingToReview => _tabs.review.queue.isEmpty;

  /// Words left in «Новые слова»: on selection, in the portion, waiting.
  int get newWordsLeft => _tabs.newWords.wordsLeft;

  /// New words not yet shown on selection.
  int get selectionLeft => _tabs.newWords.selection.length;

  /// Words in the portion being selected or learned.
  int get portionWordCount => _tabs.newWords.portion.length;

  /// Cards of the portion not yet memorized.
  int get learningCardsLeft => _tabs.newWords.learning?.length ?? 0;

  /// Cards left in «Повторение».
  int get reviewLeft => _tabs.review.queue.length;

  /// «Повторено N слов»: cards recalled in this session.
  int get recalledCount => _tabs.review.recalled;

  /// Whether there is a swipe (or «показать позже») to undo.
  bool get canUndo => _history.isNotEmpty;

  /// Progress of all cards with the changes of this session.
  Map<CardKey, CardProgress> get progress => UnmodifiableMapView(_progress);

  /// Number on the tab: [newWordsLeft] or [reviewLeft].
  int countOf(SessionTab tab) => switch (tab) {
    SessionTab.newWords => newWordsLeft,
    SessionTab.review => reviewLeft,
  };

  /// The card on screen in [tab]; `null` when the tab is empty.
  SessionCard? cardOf(SessionTab tab) => switch (tab) {
    SessionTab.newWords => _newWordsCard(),
    SessionTab.review => _reviewCard(),
  };

  /// When the next card outside this session's queue comes to review, for
  /// «повторять нечего»: the earliest due time after [now] over all
  /// progress, or `null` when nothing is scheduled.
  DateTime? nextDueAt(DateTime now) => due.nextDueAt(
    _progress.values.where((card) => !_tabs.review.queue.contains(card.key)),
    after: now,
  );

  /// Sets the size of the portions selected from now on: the daily goal
  /// moves as words are memorized and «ещё 5» is pressed. A portion that is
  /// being learned keeps its words.
  void resizePortion(int size) {
    final setup = _setup;
    _setup = (
      mode: setup.mode,
      settings: setup.settings,
      config: setup.config.withPortionSize(size),
      scheduler: setup.scheduler,
      words: setup.words,
      sides: setup.sides,
      forms: setup.forms,
    );
  }

  void switchTab(SessionTab tab) {
    _tabs = (active: tab, newWords: _tabs.newWords, review: _tabs.review);
  }

  /// Answers the [current] card: [knew] is the «знаю» swipe (left unless
  /// inverted), `false` the «не знаю» one. The screen keeps a false friend
  /// from «уже знаю» until it is revealed
  /// ([SessionCard.requiresRevealBeforeKnown]).
  ///
  /// Throws a [StateError] when the active tab is empty.
  AnswerResult answer({required bool knew, required DateTime now}) {
    final card = current;
    if (card == null) {
      throw StateError('The ${activeTab.name} tab has no card to answer');
    }
    final step = _step(card, (phase: card.phase, knew: knew, at: now));
    _remember(step.result.log, at: now);
    for (final changed in step.result.progress) {
      _progress[changed.key] = changed;
    }
    _tabs = (
      active: _activeAfter(step.newWords, step.review),
      newWords: step.newWords,
      review: step.review,
    );

    return step.result;
  }

  /// «Показать позже» on selection: the word stays new and goes to the end
  /// of the selection queue (`docs/product/learning.md`, «Принято по
  /// умолчанию», 5). Can be undone.
  ///
  /// Throws a [StateError] outside selection.
  void showLater() {
    if (current?.phase != LearningPhase.selection) {
      throw StateError('«Показать позже» works on selection only');
    }
    _remember(const [], at: null);
    _tabs = (
      active: _tabs.active,
      newWords: _tabs.newWords.postponed(),
      review: _tabs.review,
    );
  }

  /// Takes back the last swipe: its card is on screen again in the state
  /// it had, in the tab it was answered in. Earlier swipes can be undone
  /// one by one. Returns `null` when there is nothing to undo.
  UndoResult? undo() {
    if (_history.isEmpty) return null;
    final entry = _history.removeLast();
    final restore = entry.before.where((card) => !_wasNew(card)).toList();
    final remove = [for (final card in entry.before.where(_wasNew)) card.key];
    _progress
      ..removeWhere((key, _) => remove.contains(key))
      ..addAll({for (final card in restore) card.key: card});
    _tabs = entry.tabs;

    return UndoResult(restore: restore, remove: remove, logSince: entry.at);
  }

  _Step _step(SessionCard card, _Answer answer) {
    return switch (card.phase) {
      LearningPhase.selection => _select(card.word, answer),
      LearningPhase.learning => _learn(card.key, answer),
      LearningPhase.review => _review(card.key, answer),
    };
  }

  _Step _select(Word word, _Answer answer) {
    final before = _selectionCards(word, knew: answer.knew);
    final after = [for (final card in before) _selected(card, answer)];
    final learn = answer.knew
        ? const <CardKey>[]
        : [for (final card in after) card.key];

    return (
      result: AnswerResult(progress: after, log: _log(before, after, answer)),
      newWords: _tabs.newWords.afterSelection(_setup.config, learn: learn),
      review: _tabs.review,
    );
  }

  /// «Уже знаю» makes the word familiar in every enabled direction;
  /// «начать учить» starts it in the learning directions.
  List<CardProgress> _selectionCards(Word word, {required bool knew}) {
    final settings = _setup.settings;
    final directions = knew
        ? enabledDirections(settings, word.id)
        : activeDirections(settings.learningDirection, word.id);

    return [
      for (final direction in directions) _cardOf(CardKey(word.id, direction)),
    ].where(_isSelectable).toList();
  }

  CardProgress _selected(CardProgress card, _Answer answer) => answer.knew
      ? _setup.scheduler.markFamiliar(card, answer.at)
      : _setup.scheduler.startLearning(card, answer.at);

  _Step _learn(CardKey key, _Answer answer) {
    final before = _cardOf(key);
    final started = _started(before, answer.at);
    final config = _setup.config;
    if (!answer.knew) {
      return (
        result: AnswerResult(
          progress: identical(started, before) ? const [] : [started],
          log: _log([before], [started], answer),
        ),
        newWords: _tabs.newWords.afterShowAgain(key, config),
        review: _tabs.review,
      );
    }
    final after = _setup.scheduler.memorize(started, answer.at);

    return (
      result: AnswerResult(
        progress: [after],
        log: _log([before], [after], answer),
      ),
      newWords: _tabs.newWords.afterMemorized(key, config),
      review: _tabs.review,
    );
  }

  /// A new form card starts learning on its first answer; other cards in
  /// learning started on selection.
  CardProgress _started(CardProgress card, DateTime at) =>
      card.state == LearningState.newWord
      ? _setup.scheduler.startLearning(card, at)
      : card;

  _Step _review(CardKey key, _Answer answer) {
    final before = _cardOf(key);
    final keepSchedule = _tabs.review.isRetry(key);
    final after = keepSchedule ? before : _reviewed(before, answer);
    final review = answer.knew
        ? _tabs.review.afterRecalled(key)
        : _tabs.review.afterForgot(key);

    return (
      result: AnswerResult(
        progress: keepSchedule ? const [] : [after],
        log: _log([before], [after], answer),
      ),
      newWords: _tabs.newWords,
      review: review,
    );
  }

  CardProgress _reviewed(CardProgress card, _Answer answer) => answer.knew
      ? _setup.scheduler.recalled(card, answer.at)
      : _setup.scheduler.forgot(card, answer.at);

  /// In the mixed mode new words follow once reviews are done.
  SessionTab _activeAfter(NewWordsTab newWords, ReviewTab review) {
    final reviewsDone =
        mode == SessionMode.mixed &&
        _tabs.active == SessionTab.review &&
        review.queue.isEmpty;

    return reviewsDone && newWords.stage != NewWordsStage.empty
        ? SessionTab.newWords
        : _tabs.active;
  }

  void _remember(List<AnswerLogEntry> log, {required DateTime? at}) {
    _history.add((
      tabs: _tabs,
      before: [for (final entry in log) _cardOf(entry.card)],
      at: at,
    ));
  }

  SessionCard? _newWordsCard() {
    final word = _tabs.newWords.selectionWord;
    if (word != null) {
      return SessionCard(
        word: word,
        direction: _setup.sides[word.id] ?? Direction.recognition,
        phase: LearningPhase.selection,
        requiresRevealBeforeKnown: word.isFalseFriend,
      );
    }
    final key = _tabs.newWords.learningCard;

    return key == null ? null : _cardFor(key, LearningPhase.learning);
  }

  SessionCard? _reviewCard() {
    final key = _tabs.review.current;

    return key == null ? null : _cardFor(key, LearningPhase.review);
  }

  SessionCard _cardFor(CardKey key, LearningPhase phase) => SessionCard(
    word: _setup.words[key.wordId] ?? _setup.forms[key]!.word,
    direction: key.direction,
    phase: phase,
    reviewNumber: phase == LearningPhase.review ? _cardOf(key).reviewNumber : 0,
    form: _setup.forms[key],
  );

  CardProgress _cardOf(CardKey key) =>
      _progress[key] ?? CardProgress.fresh(key);

  static bool _wasNew(CardProgress card) => card.state == LearningState.newWord;

  static bool _isSelectable(CardProgress card) =>
      card.state == LearningState.newWord ||
      card.state == LearningState.familiar;

  static List<AnswerLogEntry> _log(
    List<CardProgress> before,
    List<CardProgress> after,
    _Answer answer,
  ) {
    return [
      for (var i = 0; i < after.length; i++)
        AnswerLogEntry(
          at: answer.at,
          card: after[i].key,
          phase: answer.phase,
          knew: answer.knew,
          intervalBefore: before[i].interval,
          intervalAfter: after[i].interval,
          stateBefore: before[i].state,
          stateAfter: after[i].state,
        ),
    ];
  }

  static _Setup _setupOf(SessionRequest request) {
    final settings = request.settings;
    final random = request.random ?? Random();

    return (
      mode: request.mode,
      settings: settings,
      config: request.config,
      scheduler: Scheduler(SchedulerConfig.fromSettings(settings)),
      words: {
        ...request.words,
        for (final word in request.newCandidates) word.id: word,
      },
      sides: {
        for (final word in request.newCandidates)
          word.id: _selectionSide(settings.selectionLanguage, random),
      },
      forms: request.forms.cards,
    );
  }

  static Direction _selectionSide(SelectionLanguage language, Random random) {
    return switch (language) {
      SelectionLanguage.serbian => Direction.recognition,
      SelectionLanguage.russian => Direction.production,
      SelectionLanguage.random =>
        random.nextBool() ? Direction.recognition : Direction.production,
    };
  }

  static ReviewTab _reviewTab(SessionRequest request, Map<String, Word> words) {
    final forms = request.forms.cards;
    final cards = request.mode == SessionMode.newWords
        ? const <CardProgress>[]
        : _byDueTime(request.dueCards, request.forms.due);
    final keys = {
      for (final card in cards)
        if (card.key.isForm
            ? forms.containsKey(card.key)
            : words.containsKey(card.key.wordId))
          card.key,
    };

    return ReviewTab(
      queue: CardQueue.of(
        keys,
        minGap: request.config.minCardsBetweenDirections,
      ),
    );
  }

  /// Due form cards slotted among the due word cards by due time; the word
  /// cards keep the order they were given in.
  static List<CardProgress> _byDueTime(
    List<CardProgress> words,
    List<CardProgress> forms,
  ) {
    if (forms.isEmpty) return words;
    final merged = <CardProgress>[];
    var next = 0;
    for (final word in words) {
      while (next < forms.length && _dueBefore(forms[next], word)) {
        merged.add(forms[next++]);
      }
      merged.add(word);
    }

    return merged..addAll(forms.skip(next));
  }

  static bool _dueBefore(CardProgress first, CardProgress second) {
    final (a, b) = (first.dueAt, second.dueAt);

    return a != null && b != null && a.isBefore(b);
  }

  static NewWordsTab _newWordsTab(
    SessionRequest request,
    Map<CardKey, CardProgress> progress,
    Map<String, Word> words,
  ) {
    final takesNew = request.mode != SessionMode.review;

    return NewWordsTab.start(
      candidates: takesNew ? request.newCandidates : const [],
      pending: takesNew
          ? [
              ..._learningWords(progress.values, words),
              ..._formsToLearn(request.forms.toLearn),
            ]
          : const [],
      config: request.config,
    );
  }

  /// Form cards to learn, one entry per word, in the order given.
  static List<PortionWord> _formsToLearn(List<FormCard> cards) {
    final byWord = <String, List<FormCard>>{};
    for (final card in cards) {
      (byWord[card.word.id] ??= []).add(card);
    }

    return [
      for (final forms in byWord.values)
        (word: forms.first.word, cards: [for (final card in forms) card.key]),
    ];
  }

  /// Words with cards still learning from earlier sessions, by frequency.
  static List<PortionWord> _learningWords(
    Iterable<CardProgress> progress,
    Map<String, Word> words,
  ) {
    final learning = progress.where(
      (card) =>
          !card.key.isForm &&
          card.state == LearningState.learning &&
          words.containsKey(card.key.wordId),
    );
    final cards = <String, List<CardKey>>{};
    for (final card in learning) {
      (cards[card.key.wordId] ??= []).add(card.key);
    }

    return [
      for (final MapEntry(:key, :value) in cards.entries)
        (word: words[key]!, cards: value),
    ]..sort(
      (first, second) =>
          first.word.frequencyRank.compareTo(second.word.frequencyRank),
    );
  }

  static SessionTab _initialTab(SessionMode mode, ReviewTab review) {
    return switch (mode) {
      SessionMode.newWords => SessionTab.newWords,
      SessionMode.review => SessionTab.review,
      SessionMode.mixed =>
        review.queue.isEmpty ? SessionTab.newWords : SessionTab.review,
    };
  }
}

typedef _Setup = ({
  SessionMode mode,
  AppSettings settings,
  SessionConfig config,
  Scheduler scheduler,
  Map<String, Word> words,
  Map<String, Direction> sides,
  Map<CardKey, FormCard> forms,
});

typedef _Tabs = ({SessionTab active, NewWordsTab newWords, ReviewTab review});

typedef _Undo = ({_Tabs tabs, List<CardProgress> before, DateTime? at});

typedef _Answer = ({LearningPhase phase, bool knew, DateTime at});

typedef _Step = ({AnswerResult result, NewWordsTab newWords, ReviewTab review});

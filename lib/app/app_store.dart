import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_services.dart';
import 'package:rec_po_rec/domain/catalog/user_content_snapshot.dart';
import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/answer_result.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/domain/learning/due_cards.dart' as due;
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/learning/second_direction.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/domain/learning/undo_result.dart';
import 'package:rec_po_rec/domain/learning/word_state.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';

/// App-wide state shared by all screens: the dictionary as the user sees it
/// ([catalog]), card progress, the answer log and settings.
///
/// Reads are synchronous from memory; writes update memory first, notify
/// listeners and then persist, so the interface never waits for the
/// database. Changes of user content (own words, edits, categories) are in
/// the `AppStoreUserContent` extension; they end with [reloadCatalog].
class AppStore extends ChangeNotifier {
  new(this.services);

  final AppServices services;

  var _isReady = false;
  var _settings = const AppSettings();
  var _catalog = WordCatalog(
    builtInWords: const [],
    builtInCategories: const [],
  );
  var _progress = <CardKey, CardProgress>{};
  var _log = <AnswerLogEntry>[];
  var _errorReports = <ErrorReport>[];
  var _extraPortions = 0;
  var _extraPortionsDay = -1;
  var _overloadWarnedDay = -1;

  /// Data is loaded; until then screens show the background only.
  bool get isReady => _isReady;

  AppSettings get settings => _settings;

  WordCatalog get catalog => _catalog;

  /// Stored progress; a missing card is new.
  Map<CardKey, CardProgress> get progress => Map.unmodifiable(_progress);

  /// The whole answer log, oldest first.
  List<AnswerLogEntry> get log => List.unmodifiable(_log);

  /// Words marked with «пометить ошибку», oldest first.
  List<ErrorReport> get errorReports => List.unmodifiable(_errorReports);

  DateTime now() => services.clock.now();

  /// Loads everything from storage; call once at start.
  Future<void> load() async {
    final (settings, catalog, progress, log, reports) = await (
      services.settings.load(),
      _loadCatalog(),
      services.progress.allProgress(),
      services.progress.logSince(DateTime(2000)),
      services.userContent.errorReports(),
    ).wait;
    _settings = settings;
    _catalog = catalog;
    _progress = Map.of(progress);
    _log = List.of(log);
    _errorReports = List.of(reports);
    _isReady = true;
    notifyListeners();
  }

  // ---- Derived views -------------------------------------------------------

  /// Progress of one card; a card without stored progress is new.
  CardProgress cardOf(CardKey key) => _progress[key] ?? CardProgress.fresh(key);

  /// State of a word over the directions enabled in settings.
  LearningState stateOf(String wordId) =>
      wordStateOf(wordId, enabledDirections(_settings, wordId), _progress);

  /// New words of the selected categories, most frequent first.
  List<Word> newCandidates() {
    final selected = _settings.selectedCategoryIds;

    return [
      for (final word in _catalog.words)
        if (word.categoryIds.any(selected.contains) &&
            stateOf(word.id) == LearningState.newWord)
          word,
    ];
  }

  /// Cards due for review now, limited to the selected categories unless
  /// the settings say to review all.
  List<CardProgress> dueCards() {
    final cards = due.dueForReview(
      _progress.values,
      now(),
      mode: _settings.reviewDirection,
    );

    return [
      for (final card in cards)
        if (_reviewable(card.key.wordId)) card,
    ];
  }

  /// When the next card comes to review, for «повторять нечего».
  DateTime? nextDueAt() => due.nextDueAt(_progress.values, after: now());

  /// Today's progress toward the daily goal, with today's «ещё 5».
  DailyProgress dailyProgress() => DailyProgress.fromLog(
    _log,
    now: now(),
    goal: _settings.dailyGoal,
    extraPortions: _extraPortionsToday,
  );

  Streak streak() => Streak.fromLog(_log, now: now());

  // ---- Session writes ------------------------------------------------------

  /// Saves what one swipe changed.
  Future<void> applyAnswer(AnswerResult result) async {
    for (final card in result.progress) {
      _progress[card.key] = card;
    }
    _log.addAll(result.log);
    notifyListeners();
    await services.progress.save(result.progress, log: result.log);
  }

  /// Takes back the last swipe.
  Future<void> applyUndo(UndoResult undo) async {
    final since = undo.logSince;
    undo.cards.forEach(_progress.remove);
    for (final card in undo.restore) {
      _progress[card.key] = card;
    }
    if (since != null) _log.removeWhere((entry) => _isUndone(entry, undo));
    notifyListeners();
    await services.progress.remove(undo.cards, logSince: since);
    await services.progress.save(undo.restore);
  }

  /// «Ещё 5» on the «цель выполнена» screen.
  void addExtraPortion() {
    _extraPortions = _extraPortionsToday + 1;
    _extraPortionsDay = localDayNumber(now());
    notifyListeners();
  }

  /// Whether to show the overload warning now; it is shown once a day.
  bool takeOverloadWarning() {
    final today = localDayNumber(now());
    final warn = dailyProgress().shouldWarnOverload(
      warnedToday: _overloadWarnedDay == today,
    );
    if (warn) _overloadWarnedDay = today;

    return warn;
  }

  // ---- Settings and progress ----------------------------------------------

  /// Saves new settings. Enabling a second direction puts the cards of
  /// already memorized words on review after one day.
  Future<void> updateSettings(AppSettings next) async {
    final added = secondDirectionCards(
      _progress.values,
      settings: next,
      now: now(),
    );
    _settings = next;
    for (final card in added) {
      _progress[card.key] = card;
    }
    notifyListeners();
    await services.settings.save(next);
    if (added.isNotEmpty) await services.progress.save(added);
  }

  /// Saves progress changed outside a session, for example «начать учить»
  /// in the word list.
  Future<void> saveProgress(List<CardProgress> cards) async {
    for (final card in cards) {
      _progress[card.key] = card;
    }
    notifyListeners();
    await services.progress.save(cards);
  }

  /// «Сбросить прогресс» of the given words; the log stays.
  Future<void> resetWords(Iterable<String> wordIds) async {
    final ids = wordIds.toSet();
    _progress.removeWhere((key, _) => ids.contains(key.wordId));
    notifyListeners();
    await services.progress.resetWords(ids);
  }

  Future<void> resetAllProgress() =>
      resetWords({for (final key in _progress.keys) key.wordId});

  // ---- Error reports -------------------------------------------------------

  Future<void> reportError(ErrorReport report) async {
    _errorReports
      ..removeWhere((old) => old.wordId == report.wordId)
      ..add(report);
    notifyListeners();
    await services.userContent.addErrorReport(report);
  }

  Future<void> deleteErrorReport(String wordId) async {
    _errorReports.removeWhere((report) => report.wordId == wordId);
    notifyListeners();
    await services.userContent.deleteErrorReport(wordId);
  }

  // ---- User content --------------------------------------------------------

  /// Rebuilds [catalog] after the user content changed in storage.
  Future<void> reloadCatalog() async {
    _catalog = await _loadCatalog();
    notifyListeners();
  }

  /// The catalog compares Serbian text in either script, so a duplicate
  /// typed in Cyrillic is found too.
  Future<WordCatalog> _loadCatalog() async {
    final (words, categories, snapshot) = await (
      services.dictionary.words(),
      services.dictionary.categories(),
      UserContentSnapshot.load(services.userContent),
    ).wait;

    return WordCatalog(
      builtInWords: words,
      builtInCategories: categories,
      userContent: snapshot,
      normalize: TextNormalizer.serbianKey,
    );
  }

  int get _extraPortionsToday =>
      _extraPortionsDay == localDayNumber(now()) ? _extraPortions : 0;

  bool _reviewable(String wordId) {
    if (_settings.reviewAllCategories) return true;
    final word = _catalog.wordById(wordId);

    return word != null &&
        word.categoryIds.any(_settings.selectedCategoryIds.contains);
  }

  static bool _isUndone(AnswerLogEntry entry, UndoResult undo) =>
      !entry.at.isBefore(undo.logSince!) && undo.cards.contains(entry.card);
}

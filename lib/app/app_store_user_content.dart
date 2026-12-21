import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/scheduler.dart';
import 'package:rec_po_rec/domain/learning/scheduler_config.dart';
import 'package:rec_po_rec/domain/learning/undo_result.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Changes of the user's own words and categories, edits of built-in words
/// and hidden words (`docs/product/dictionary.md`, «Свои слова и правки»).
extension AppStoreUserContent on AppStore {
  /// Adds or replaces an own word.
  Future<void> saveCustomWord(Word word) async {
    await services.userContent.saveCustomWord(word);
    await reloadCatalog();
  }

  /// Deletes an own word with its progress, or hides a built-in word.
  Future<void> deleteWord(String wordId) async {
    final word = catalog.wordById(wordId);
    if (word == null) return;
    if (word.isCustom) {
      await services.userContent.deleteCustomWord(wordId);
      await deleteErrorReport(wordId);
      await resetWords([wordId]);
    } else {
      await services.userContent.setHidden(wordId, hidden: true);
    }
    await reloadCatalog();
  }

  /// Brings back a hidden built-in word.
  Future<void> restoreWord(String wordId) async {
    await services.userContent.setHidden(wordId, hidden: false);
    await reloadCatalog();
  }

  /// Saves the user's edit of a built-in word.
  Future<void> saveEdit(WordEdit edit) async {
    await services.userContent.saveEdit(edit);
    await reloadCatalog();
  }

  /// «Вернуть исходное».
  Future<void> revertEdit(String wordId) async {
    await services.userContent.deleteEdit(wordId);
    await reloadCatalog();
  }

  Future<void> saveCustomCategory(Category category) async {
    await services.userContent.saveCustomCategory(category);
    await reloadCatalog();
  }

  Future<void> deleteCustomCategory(String categoryId) async {
    await services.userContent.deleteCustomCategory(categoryId);
    await updateSettings(
      settings.copyWith(
        selectedCategoryIds: {...settings.selectedCategoryIds}
          ..remove(categoryId),
      ),
    );
    await reloadCatalog();
  }

  /// Adds a word to a category or takes it out.
  Future<void> setMembership(
    String wordId,
    String categoryId, {
    required bool member,
  }) async {
    await services.userContent.setMembership(
      wordId,
      categoryId,
      member: member,
    );
    await reloadCatalog();
  }

  /// «Очистить» an own category: its words leave it, own words that were
  /// only there move to «Свои слова».
  Future<void> clearCategory(String categoryId) async {
    for (final word in catalog.wordsIn(categoryId)) {
      await services.userContent.setMembership(
        word.id,
        categoryId,
        member: false,
      );
      if (word.isCustom) await _dropCategory(word, categoryId);
    }
    await reloadCatalog();
  }

  /// Adds imported words as own words to [categoryId]; returns how many.
  Future<int> importWords(
    List<ImportedWord> words, {
    required String categoryId,
  }) async {
    final stamp = now().microsecondsSinceEpoch;
    var index = 0;
    for (final imported in words) {
      await services.userContent.saveCustomWord(
        _customWord(
          imported,
          id: 'custom-$stamp-$index',
          categoryId: categoryId,
        ),
      );
      index += 1;
    }
    await reloadCatalog();

    return index;
  }

  /// «Начать учить» for a familiar or new word from its card.
  Future<void> startLearningWord(String wordId) async {
    await startLearningWords([wordId]);
  }

  /// «Начать учить» for words picked in a list: the new and familiar cards
  /// of the learning direction go to learning, other words stay as they
  /// are. Returns what takes it back.
  Future<UndoResult> startLearningWords(Iterable<String> wordIds) {
    final scheduler = Scheduler(SchedulerConfig.fromSettings(settings));

    return _moveCards([
      for (final wordId in wordIds)
        for (final direction in activeDirections(
          settings.learningDirection,
          wordId,
        ))
          if (_canStart(cardOf(CardKey(wordId, direction))))
            scheduler.startLearning(cardOf(CardKey(wordId, direction)), now()),
    ]);
  }

  /// «Уже знаю» for words picked in a list: new words become familiar in
  /// every enabled direction, as on selection; other words stay as they
  /// are. Returns what takes it back.
  Future<UndoResult> markWordsKnown(Iterable<String> wordIds) {
    final scheduler = Scheduler(SchedulerConfig.fromSettings(settings));

    return _moveCards([
      for (final wordId in wordIds)
        if (stateOf(wordId) == LearningState.newWord)
          for (final direction in enabledDirections(settings, wordId))
            scheduler.markFamiliar(cardOf(CardKey(wordId, direction)), now()),
    ]);
  }

  /// Hides built-in words; own words are left alone.
  Future<void> hideWords(Iterable<String> wordIds) =>
      _setHidden(wordIds.where(_isBuiltIn).toList(), hidden: true);

  /// Brings back several hidden words.
  Future<void> restoreWords(Iterable<String> wordIds) =>
      _setHidden(wordIds.toList(), hidden: false);

  /// Adds words to a category.
  Future<void> addToCategory(
    Iterable<String> wordIds,
    String categoryId,
  ) async {
    for (final wordId in wordIds.toList()) {
      await services.userContent.setMembership(
        wordId,
        categoryId,
        member: true,
      );
    }
    await reloadCatalog();
  }

  /// A fresh id for an own word or category.
  String newCustomId(String prefix) =>
      '$prefix-${now().microsecondsSinceEpoch}';

  /// Saves [cards] and tells how to put back what they replace.
  Future<UndoResult> _moveCards(List<CardProgress> cards) async {
    final undo = UndoResult(
      restore: [for (final card in cards) ?progress[card.key]],
      remove: [
        for (final card in cards)
          if (!progress.containsKey(card.key)) card.key,
      ],
    );
    if (cards.isNotEmpty) await saveProgress(cards);

    return undo;
  }

  bool _isBuiltIn(String wordId) =>
      !(catalog.wordById(wordId)?.isCustom ?? true);

  Future<void> _setHidden(List<String> wordIds, {required bool hidden}) async {
    for (final wordId in wordIds) {
      await services.userContent.setHidden(wordId, hidden: hidden);
    }
    await reloadCatalog();
  }

  Future<void> _dropCategory(Word word, String categoryId) async {
    final rest = [...word.categoryIds]..remove(categoryId);
    await services.userContent.saveCustomWord(word.copyWith(categoryIds: rest));
  }

  static bool _canStart(CardProgress card) =>
      card.state == LearningState.newWord ||
      card.state == LearningState.familiar;

  static Word _customWord(
    ImportedWord imported, {
    required String id,
    required String categoryId,
  }) {
    final example = imported.example;

    return Word(
      id: id,
      serbian: imported.serbian,
      translation: imported.translation,
      frequencyRank: 1 << 30,
      examples: [?example],
      categoryIds: [categoryId],
      isCustom: true,
    );
  }
}

import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/due_cards.dart' as due;
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';

/// What the dictionary screens read from and write to the [AppStore] on top
/// of its own methods.
extension DictionaryStore on AppStore {
  /// Ticks or unticks «учить» of a category.
  Future<void> setCategorySelected(
    String categoryId, {
    required bool selected,
  }) {
    final ids = {...settings.selectedCategoryIds};
    if (selected) {
      ids.add(categoryId);
    } else {
      ids.remove(categoryId);
    }

    return updateSettings(settings.copyWith(selectedCategoryIds: ids));
  }

  /// «Сбросить прогресс» of a category: its words become new.
  Future<void> resetCategoryProgress(String categoryId) =>
      resetWords([for (final word in catalog.wordsIn(categoryId)) word.id]);

  /// Creates an own category after the existing ones; returns its id.
  Future<String> createCustomCategory({
    required String title,
    required String iconName,
  }) async {
    final id = newCustomId('category');
    final orders = [
      for (final category in catalog.categories)
        if (category.isCustom) category.sortOrder,
    ];
    final last = orders.fold(0, (max, order) => order > max ? order : max);
    await saveCustomCategory(
      Category(
        id: id,
        title: title,
        sortOrder: last + 10,
        iconName: iconName,
        isCustom: true,
      ),
    );

    return id;
  }

  /// Words that are the same word as [serbian], typed in either script:
  /// case and spacing do not matter, diacritics do. [exceptWordId] is the
  /// word being edited.
  List<Word> wordsWithSerbian(String serbian, {String? exceptWordId}) {
    final key = TextNormalizer.serbianKey(serbian);
    if (key.isEmpty) return const [];

    return [
      for (final word in catalog.words)
        if (word.id != exceptWordId &&
            TextNormalizer.serbianKey(word.serbian) == key)
          word,
    ];
  }

  /// A word of the catalog or a hidden one, for lists that outlive words.
  Word? wordOrHidden(String wordId) =>
      catalog.wordById(wordId) ??
      catalog.hiddenWords.where((word) => word.id == wordId).firstOrNull;

  /// Words remembered: on review or mastered.
  int memorizedCount(Iterable<Word> words) =>
      words.where((word) => _isMemorized(stateOf(word.id))).length;

  /// New words of [categoryIds]; a word in two of them counts once.
  int newWordsIn(Set<String> categoryIds) => catalog.words
      .where(
        (word) =>
            word.categoryIds.any(categoryIds.contains) &&
            stateOf(word.id) == LearningState.newWord,
      )
      .length;

  /// Saves the categories chosen in «Что учить».
  Future<void> selectCategories(Set<String> categoryIds) =>
      updateSettings(settings.copyWith(selectedCategoryIds: categoryIds));

  /// The earliest review among the cards of the enabled directions of the
  /// word; `null` when none is scheduled.
  DateTime? nextReviewOf(String wordId) => due.nextDueAt([
    for (final direction in enabledDirections(settings, wordId))
      cardOf(CardKey(wordId, direction)),
  ]);

  /// The person's «пометить ошибку» of the word, if any.
  ErrorReport? errorReportOf(String wordId) =>
      errorReports.where((report) => report.wordId == wordId).firstOrNull;

  /// The word can be sent to learning from a list: it is new or familiar.
  bool canStartLearning(String wordId) {
    final state = stateOf(wordId);

    return state == LearningState.newWord || state == LearningState.familiar;
  }

  static bool _isMemorized(LearningState state) =>
      state == LearningState.reviewing || state == LearningState.mastered;
}

import 'package:flutter/foundation.dart' show immutable;
import 'package:rec_po_rec/domain/catalog/user_content_snapshot.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/dictionary_repository.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';

/// The dictionary as the user sees it: built-in words with the user's edits
/// and extra category memberships, plus own words and categories, without
/// hidden words. Immutable; rebuild it after the user content changes.
///
/// - An edit wins over the shipped translation, examples and photo, and
///   marks the word `isEdited`.
/// - Category ids of a word are its own ones followed by the extra
///   memberships, limited to categories that exist. An own word without
///   categories belongs to "Свои слова".
/// - Built-in words come first, ordered by frequency rank, then own words
///   in the order they were added.
/// - Categories: built-in by `sortOrder`, then own by `sortOrder`, then
///   "Свои слова", which is always there.
/// - An own word or category whose id is taken by a built-in one is left
///   out.
@immutable
class WordCatalog {
  factory({
    required List<Word> builtInWords,
    required List<Category> builtInCategories,
    UserContentSnapshot userContent = const UserContentSnapshot(),
    String Function(String text) normalize = simpleNormalize,
  }) {
    final categories = _categories(
      builtInCategories,
      userContent.customCategories,
    );
    final all = _merged(builtInWords, userContent, categories);
    final hidden = userContent.hiddenWordIds;

    return WordCatalog._(
      [...all.where((word) => !hidden.contains(word.id))],
      hiddenWords: List.unmodifiable(
        all.where((word) => hidden.contains(word.id)),
      ),
      categories: categories,
      normalize: normalize,
    );
  }

  new _(
    List<Word> words, {
    required this.hiddenWords,
    required this.categories,
    required this.normalize,
  }) : words = List.unmodifiable(words),
       _byId = {for (final word in words) word.id: word},
       _byCategory = _group(words, (word) => word.categoryIds),
       _bySerbian = _group(words, (word) => [normalize(word.serbian)]),
       _pairedBy = {for (final word in words) ?word.aspectPairId: word};

  /// Title of the [Category.customWordsId] category when the dictionary
  /// does not define it.
  static const customWordsTitle = 'Свои слова';

  /// Sort order given to "Свои слова"; it is listed last regardless.
  static const int customWordsSortOrder = 1 << 30;

  /// Words of the catalog, without hidden ones.
  final List<Word> words;

  /// Built-in words the user deleted, edits applied; they can be restored.
  final List<Word> hiddenWords;

  /// All categories in display order; "Свои слова" is the last one.
  final List<Category> categories;

  /// Normalization used to compare Serbian text in [findBySerbian].
  final String Function(String text) normalize;

  final Map<String, Word> _byId;

  final Map<String, List<Word>> _byCategory;

  final Map<String, List<Word>> _bySerbian;

  /// Word id → the verb that names it as its aspect pair.
  final Map<String, Word> _pairedBy;

  /// Lower case without surrounding spaces. The script task brings a full
  /// normalization (both scripts, diacritics) to pass as `normalize`.
  static String simpleNormalize(String text) => text.trim().toLowerCase();

  static Future<WordCatalog> load({
    required DictionaryRepository dictionary,
    required UserContentRepository userContent,
  }) async {
    final (words, categories, user) = await (
      dictionary.words(),
      dictionary.categories(),
      UserContentSnapshot.load(userContent),
    ).wait;

    return WordCatalog(
      builtInWords: words,
      builtInCategories: categories,
      userContent: user,
    );
  }

  /// A word of the catalog; `null` for an unknown or hidden word.
  Word? wordById(String id) => _byId[id];

  Category? categoryById(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }

    return null;
  }

  /// Words of the category, in catalog order.
  List<Word> wordsIn(String categoryId) =>
      List.unmodifiable(_byCategory[categoryId] ?? const <Word>[]);

  int wordCount(String categoryId) => _byCategory[categoryId]?.length ?? 0;

  /// The other verb of the aspect pair of [wordId]: the one it names, or
  /// else the one that names it. `null` if there is none in the catalog.
  Word? aspectPair(String wordId) {
    final word = _byId[wordId];
    if (word == null) return null;
    final pairId = word.aspectPairId;

    return pairId == null ? _pairedBy[wordId] : _byId[pairId];
  }

  /// Words whose Serbian text equals [serbian] after [normalize].
  List<Word> findBySerbian(String serbian) =>
      List.unmodifiable(_bySerbian[normalize(serbian)] ?? const <Word>[]);

  /// Whether the catalog already has [serbian], ignoring the word
  /// [exceptWordId] (the word being edited).
  bool containsSerbian(String serbian, {String? exceptWordId}) =>
      findBySerbian(serbian).any((word) => word.id != exceptWordId);

  /// Built-in words by rank with user content applied, then own words.
  static List<Word> _merged(
    List<Word> builtIn,
    UserContentSnapshot user,
    List<Category> categories,
  ) {
    final merge = _Merge(user, {
      for (final category in categories) category.id,
    });
    final builtInIds = {for (final word in builtIn) word.id};

    return [
      ..._sorted(builtIn, _byRank).map(merge.builtIn),
      ...user.customWords
          .where((word) => !builtInIds.contains(word.id))
          .map(merge.custom),
    ];
  }

  static List<Category> _categories(
    List<Category> builtIn,
    List<Category> custom,
  ) {
    final builtInIds = {for (final category in builtIn) category.id};
    bool isOwnWords(Category category) => category.id == Category.customWordsId;
    final ownCategories = custom.where(
      (category) => !isOwnWords(category) && !builtInIds.contains(category.id),
    );

    return List<Category>.unmodifiable(<Category>[
      ..._sorted(
        builtIn.where((category) => !isOwnWords(category)),
        _bySortOrder,
      ),
      ..._sorted(ownCategories, _bySortOrder),
      builtIn.where(isOwnWords).firstOrNull ?? _ownWordsCategory,
    ]);
  }

  static const Category _ownWordsCategory = Category(
    id: Category.customWordsId,
    title: customWordsTitle,
    sortOrder: customWordsSortOrder,
  );

  static int _byRank(Word left, Word right) =>
      left.frequencyRank.compareTo(right.frequencyRank);

  static int _bySortOrder(Category left, Category right) =>
      left.sortOrder.compareTo(right.sortOrder);

  /// Sorted copy that keeps the given order of equal elements.
  static List<T> _sorted<T>(Iterable<T> items, Comparator<T> compare) {
    final indexed = [...items.indexed]
      ..sort((left, right) {
        final order = compare(left.$2, right.$2);

        return order == 0 ? left.$1.compareTo(right.$1) : order;
      });

    return [for (final (_, item) in indexed) item];
  }

  static Map<String, List<Word>> _group(
    List<Word> words,
    Iterable<String> Function(Word word) keys,
  ) {
    final groups = <String, List<Word>>{};
    for (final word in words) {
      for (final key in keys(word)) {
        (groups[key] ??= []).add(word);
      }
    }

    return groups;
  }
}

/// Applies user content to the words of the catalog.
class _Merge {
  const new(this._user, this._categoryIds);

  final UserContentSnapshot _user;

  /// Ids of the categories that exist.
  final Set<String> _categoryIds;

  Word builtIn(Word word) {
    final edit = _user.edits[word.id];
    final edited = edit == null
        ? word
        : word.copyWith(
            translation: edit.translation,
            examples: edit.examples,
            imageAsset: edit.imagePath,
            isEdited: true,
          );

    return edited.copyWith(categoryIds: _withExtra(word.id, word.categoryIds));
  }

  Word custom(Word word) => word.copyWith(
    categoryIds: _withExtra(
      word.id,
      word.categoryIds.isEmpty
          ? const [Category.customWordsId]
          : word.categoryIds,
    ),
  );

  List<String> _withExtra(String wordId, List<String> own) => List.unmodifiable(
    {...own, ...?_user.extraMemberships[wordId]}.where(_categoryIds.contains),
  );
}

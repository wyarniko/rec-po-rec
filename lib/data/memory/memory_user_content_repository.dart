import 'package:rec_po_rec/data/memory/stable_sort.dart';
import 'package:rec_po_rec/data/sqlite/word_rows.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';

/// [UserContentRepository] in memory, for tests; behaves like
/// `SqliteUserContentRepository` (same order of own words and categories,
/// `isCustom` set on read, one error report per word).
class MemoryUserContentRepository implements UserContentRepository {
  new();

  final _words = <String, Word>{};

  final _categories = <String, Category>{};

  final _memberships = <String, Set<String>>{};

  final _edits = <String, WordEdit>{};

  final _hidden = <String>{};

  final _reports = <String, ErrorReport>{};

  @override
  Future<List<Word>> customWords() => Future.value([..._words.values]);

  @override
  Future<void> saveCustomWord(Word word) {
    _words[word.id] = _asCustom(word, {...word.categoryIds}.toList());

    return Future.value();
  }

  @override
  Future<void> deleteCustomWord(String wordId) {
    _words.remove(wordId);
    _memberships.remove(wordId);

    return Future.value();
  }

  @override
  Future<List<Category>> customCategories() => Future.value(
    _categories.values.sortedStably(
      (left, right) => left.sortOrder.compareTo(right.sortOrder),
    ),
  );

  @override
  Future<void> saveCustomCategory(Category category) {
    _categories[category.id] = Category(
      id: category.id,
      title: category.title,
      sortOrder: category.sortOrder,
      iconName: category.iconName,
      isCustom: true,
    );

    return Future.value();
  }

  @override
  Future<void> deleteCustomCategory(String categoryId) {
    _categories.remove(categoryId);
    _words.updateAll(
      (_, word) => word.copyWith(
        categoryIds: [...word.categoryIds.where((id) => id != categoryId)],
      ),
    );
    for (final wordId in [..._memberships.keys]) {
      _setMembership(wordId, categoryId, member: false);
    }

    return Future.value();
  }

  @override
  Future<Map<String, Set<String>>> extraMemberships() => Future.value({
    for (final MapEntry(:key, :value) in _memberships.entries) key: {...value},
  });

  @override
  Future<void> setMembership(
    String wordId,
    String categoryId, {
    required bool member,
  }) {
    _setMembership(wordId, categoryId, member: member);

    return Future.value();
  }

  @override
  Future<Map<String, WordEdit>> edits() => Future.value({..._edits});

  @override
  Future<void> saveEdit(WordEdit edit) {
    _edits[edit.wordId] = edit;

    return Future.value();
  }

  @override
  Future<void> deleteEdit(String wordId) {
    _edits.remove(wordId);

    return Future.value();
  }

  @override
  Future<Set<String>> hiddenWordIds() => Future.value({..._hidden});

  @override
  Future<void> setHidden(String wordId, {required bool hidden}) {
    if (hidden) {
      _hidden.add(wordId);
    } else {
      _hidden.remove(wordId);
    }

    return Future.value();
  }

  @override
  Future<List<ErrorReport>> errorReports() => Future.value(
    _reports.values.sortedStably((left, right) => left.at.compareTo(right.at)),
  );

  @override
  Future<void> addErrorReport(ErrorReport report) {
    _reports
      ..remove(report.wordId)
      ..[report.wordId] = report;

    return Future.value();
  }

  @override
  Future<void> deleteErrorReport(String wordId) {
    _reports.remove(wordId);

    return Future.value();
  }

  void _setMembership(
    String wordId,
    String categoryId, {
    required bool member,
  }) {
    final categories = _memberships[wordId] ??= {};
    if (member) {
      categories.add(categoryId);
    } else {
      categories.remove(categoryId);
    }
    if (categories.isEmpty) _memberships.remove(wordId);
  }

  /// [word] as the SQLite version reads it back: `isCustom` set.
  static Word _asCustom(Word word, List<String> categoryIds) =>
      WordRows.fromRow(
        WordRows.toRow(word),
        categoryIds: categoryIds,
        isCustom: true,
      );
}

import 'dart:convert';

import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/sql_values.dart';
import 'package:rec_po_rec/data/sqlite/word_rows.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/user_content_repository.dart';
import 'package:sqflite/sqflite.dart';

/// [UserContentRepository] over the user database.
///
/// - Own words and own categories keep the order they were first saved in
///   (categories by `sortOrder` first); saving again keeps the position.
///   They are always read back with `isCustom` set.
/// - Deleting an own word also drops its extra memberships; deleting an own
///   category removes it from every word.
/// - One error report per word: a new report replaces the previous one.
class SqliteUserContentRepository implements UserContentRepository {
  const new(this._database);

  final Database _database;

  @override
  Future<List<Word>> customWords() async {
    final (rows, memberships) = await (
      _database.query('custom_words', orderBy: 'rowid'),
      _database.query('custom_word_categories', orderBy: 'word_id, position'),
    ).wait;
    final categoryIds = WordRows.groupMemberships(memberships);

    return [
      for (final row in rows)
        WordRows.fromRow(
          row,
          categoryIds: categoryIds[row['id']] ?? const [],
          isCustom: true,
        ),
    ];
  }

  @override
  Future<void> saveCustomWord(Word word) => _database.transaction((txn) async {
    await _upsert(txn, 'custom_words', WordRows.toRow(word));
    final batch = txn.batch();
    batch.delete(
      'custom_word_categories',
      where: 'word_id = ?',
      whereArgs: [word.id],
    );
    for (final (position, categoryId) in word.categoryIds.toSet().indexed) {
      batch.insert('custom_word_categories', {
        'word_id': word.id,
        'category_id': categoryId,
        'position': position,
      });
    }
    await batch.commit(noResult: true);
  });

  @override
  Future<void> deleteCustomWord(String wordId) => _deleteWhere({
    'custom_words': 'id',
    'custom_word_categories': 'word_id',
    'category_memberships': 'word_id',
  }, wordId);

  @override
  Future<List<Category>> customCategories() async {
    final rows = await _database.query(
      'custom_categories',
      orderBy: 'sort_order, rowid',
    );

    return [
      for (final row in rows)
        Category(
          id: row['id']! as String,
          title: row['title']! as String,
          sortOrder: row['sort_order']! as int,
          iconName: row['icon'] as String?,
          isCustom: true,
        ),
    ];
  }

  @override
  Future<void> saveCustomCategory(Category category) => _database.transaction(
    (txn) => _upsert(txn, 'custom_categories', {
      'id': category.id,
      'title': category.title,
      'sort_order': category.sortOrder,
      'icon': category.iconName,
    }),
  );

  @override
  Future<void> deleteCustomCategory(String categoryId) => _deleteWhere({
    'custom_categories': 'id',
    'custom_word_categories': 'category_id',
    'category_memberships': 'category_id',
  }, categoryId);

  @override
  Future<Map<String, Set<String>>> extraMemberships() async {
    final rows = await _database.query(
      'category_memberships',
      orderBy: 'rowid',
    );
    final result = <String, Set<String>>{};
    for (final row in rows) {
      (result[row['word_id']! as String] ??= {}).add(
        row['category_id']! as String,
      );
    }

    return result;
  }

  @override
  Future<void> setMembership(
    String wordId,
    String categoryId, {
    required bool member,
  }) async {
    final row = {'word_id': wordId, 'category_id': categoryId};
    if (member) {
      await _insertOrIgnore('category_memberships', row);
    } else {
      await _database.delete(
        'category_memberships',
        where: 'word_id = ? AND category_id = ?',
        whereArgs: [wordId, categoryId],
      );
    }
  }

  @override
  Future<Map<String, WordEdit>> edits() async {
    final rows = await _database.query('word_edits');

    return {for (final edit in rows.map(_edit)) edit.wordId: edit};
  }

  @override
  Future<void> saveEdit(WordEdit edit) => _database.insert('word_edits', {
    'word_id': edit.wordId,
    'translation': edit.translation,
    'examples': switch (edit.examples) {
      null => null,
      final examples => jsonEncode(DictionaryJson.examplesToJson(examples)),
    },
    'image': edit.imagePath,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> deleteEdit(String wordId) =>
      _deleteWhere({'word_edits': 'word_id'}, wordId);

  @override
  Future<Set<String>> hiddenWordIds() async {
    final rows = await _database.query('hidden_words', orderBy: 'rowid');

    return {for (final row in rows) row['word_id']! as String};
  }

  @override
  Future<void> setHidden(String wordId, {required bool hidden}) => hidden
      ? _insertOrIgnore('hidden_words', {'word_id': wordId})
      : _deleteWhere({'hidden_words': 'word_id'}, wordId);

  @override
  Future<List<ErrorReport>> errorReports() async {
    final rows = await _database.query(
      'error_reports',
      orderBy: 'at_us, rowid',
    );

    return [
      for (final row in rows)
        ErrorReport(
          wordId: row['word_id']! as String,
          at: SqlValues.readTime(row['at_us'])!,
          comment: row['comment'] as String?,
        ),
    ];
  }

  @override
  Future<void> addErrorReport(ErrorReport report) =>
      _database.insert('error_reports', {
        'word_id': report.wordId,
        'at_us': SqlValues.time(report.at),
        'comment': report.comment,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  @override
  Future<void> deleteErrorReport(String wordId) =>
      _deleteWhere({'error_reports': 'word_id'}, wordId);

  Future<void> _insertOrIgnore(String table, Map<String, Object?> row) =>
      _database.insert(table, row, conflictAlgorithm: ConflictAlgorithm.ignore);

  /// Deletes the rows whose column (table → column) equals [value], in one
  /// transaction.
  Future<void> _deleteWhere(Map<String, String> columns, String value) =>
      _database.transaction((txn) async {
        final batch = txn.batch();
        for (final MapEntry(key: table, value: column) in columns.entries) {
          batch.delete(table, where: '$column = ?', whereArgs: [value]);
        }
        await batch.commit(noResult: true);
      });

  /// Updates the row with the same `id`, or inserts it: unlike
  /// `INSERT OR REPLACE` this keeps the row's position. SQLite on Android 8
  /// has no `ON CONFLICT DO UPDATE`.
  static Future<void> _upsert(
    Transaction txn,
    String table,
    Map<String, Object?> row,
  ) async {
    final updated = await txn.update(
      table,
      row,
      where: 'id = ?',
      whereArgs: [row['id']],
    );
    if (updated == 0) await txn.insert(table, row);
  }

  static WordEdit _edit(Map<String, Object?> row) {
    final examples = row['examples'] as String?;

    return WordEdit(
      wordId: row['word_id']! as String,
      translation: row['translation'] as String?,
      examples: examples == null
          ? null
          : DictionaryJson.examplesFromJson(jsonDecode(examples)),
      imagePath: row['image'] as String?,
    );
  }
}

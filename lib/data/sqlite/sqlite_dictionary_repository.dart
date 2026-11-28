import 'package:rec_po_rec/data/sqlite/word_rows.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/dictionary_repository.dart';
import 'package:sqflite/sqflite.dart';

/// [DictionaryRepository] over the dictionary database, opened by
/// `DictionaryDatabase.open`.
class SqliteDictionaryRepository implements DictionaryRepository {
  const new(this._database);

  final Database _database;

  /// Ordered by `sortOrder`, ties in file order.
  @override
  Future<List<Category>> categories() async {
    final rows = await _database.query(
      'categories',
      orderBy: 'sort_order, rowid',
    );

    return [
      for (final row in rows)
        Category(
          id: row['id']! as String,
          title: row['title']! as String,
          sortOrder: row['sort_order']! as int,
          groupTitle: row['group_title'] as String?,
        ),
    ];
  }

  /// In file order.
  @override
  Future<List<Word>> words() async {
    final (rows, memberships) = await (
      _database.query('words', orderBy: 'rowid'),
      _database.query('word_categories', orderBy: 'word_id, position'),
    ).wait;
    final categoryIds = WordRows.groupMemberships(memberships);

    return [
      for (final row in rows)
        WordRows.fromRow(row, categoryIds: categoryIds[row['id']] ?? const []),
    ];
  }
}

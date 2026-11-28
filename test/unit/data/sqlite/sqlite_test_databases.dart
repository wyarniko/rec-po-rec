import 'dart:io';

import 'package:path/path.dart' show join;
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/dictionary_database.dart';
import 'package:rec_po_rec/data/sqlite/user_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database files in a fresh temporary directory, opened with the FFI
/// factory; [dispose] closes them and deletes the directory.
class SqliteTestDatabases {
  new _(this.directory);

  static Future<SqliteTestDatabases> create() async {
    sqfliteFfiInit();

    return SqliteTestDatabases._(
      await Directory.systemTemp.createTemp('rec_po_rec_test_'),
    );
  }

  final Directory directory;

  final _open = <Database>[];

  DatabaseFactory get factory => databaseFactoryFfi;

  String get dictionaryPath =>
      join(directory.path, DictionaryDatabase.fileName);

  String get userPath => join(directory.path, UserDatabase.fileName);

  Future<Database> openDictionary(DictionaryData data) =>
      openDictionaryJson(DictionaryJson.encode(data));

  Future<Database> openDictionaryJson(String json) => _track(
    DictionaryDatabase.open(
      factory,
      dictionaryPath,
      loadJson: () async => json,
    ),
  );

  Future<Database> openUser({List<List<String>>? migrations}) => _track(
    migrations == null
        ? UserDatabase.open(factory, userPath)
        : UserDatabase.open(factory, userPath, migrations: migrations),
  );

  Future<void> close(Database database) async {
    _open.remove(database);
    await database.close();
  }

  Future<void> dispose() async {
    for (final database in [..._open]) {
      await close(database);
    }
    await directory.delete(recursive: true);
  }

  Future<Database> _track(Future<Database> opening) async {
    final database = await opening;
    _open.add(database);

    return database;
  }
}

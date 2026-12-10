import 'dart:convert';
import 'dart:isolate';

import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/word_rows.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:sqflite/sqflite.dart';

/// The dictionary database `dictionary.db`: a copy of the shipped dictionary
/// file in tables. It holds no user data and is rebuilt from the file
/// whenever the file's `version` differs from the one recorded here.
///
/// Tables:
/// - `meta (key, value)` — `version` of the dictionary file;
/// - `categories (id, title, sort_order, group_title)`;
/// - `words (id, serbian, translation, frequency_rank, part_of_speech,
///   gender, aspect, aspect_pair_id, first_person, stress_index, forms,
///   examples, image, is_false_friend, is_translation_unverified)` — forms
///   and examples as JSON;
/// - `word_categories (word_id, category_id, position)`;
/// - `form_sentences (word_id, position, sentence)` — sentences for the form
///   drills (ADR 0004), each as JSON in the dictionary file format.
abstract final class DictionaryDatabase {
  static const fileName = 'dictionary.db';

  /// Layout of the tables. Raising it drops and recreates them, which also
  /// forces a rebuild from the file.
  static const schemaVersion = 2;

  static const _tables = [
    'form_sentences',
    'word_categories',
    'words',
    'categories',
    'meta',
  ];

  static const _createStatements = [
    'CREATE TABLE meta (key TEXT PRIMARY KEY NOT NULL, value TEXT NOT NULL)',
    '''
    CREATE TABLE categories (
      id TEXT PRIMARY KEY NOT NULL,
      title TEXT NOT NULL,
      sort_order INTEGER NOT NULL,
      group_title TEXT
    )''',
    '''
    CREATE TABLE words (
      id TEXT PRIMARY KEY NOT NULL,
      serbian TEXT NOT NULL,
      translation TEXT NOT NULL,
      frequency_rank INTEGER NOT NULL,
      part_of_speech TEXT,
      gender TEXT,
      aspect TEXT,
      aspect_pair_id TEXT,
      first_person TEXT,
      stress_index INTEGER,
      forms TEXT NOT NULL,
      examples TEXT NOT NULL,
      image TEXT,
      is_false_friend INTEGER NOT NULL,
      is_translation_unverified INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE word_categories (
      word_id TEXT NOT NULL,
      category_id TEXT NOT NULL,
      position INTEGER NOT NULL,
      PRIMARY KEY (word_id, category_id)
    )''',
    'CREATE INDEX word_categories_category ON word_categories (category_id)',
    '''
    CREATE TABLE form_sentences (
      word_id TEXT NOT NULL,
      position INTEGER NOT NULL,
      sentence TEXT NOT NULL,
      PRIMARY KEY (word_id, position)
    )''',
  ];

  /// Opens the database at [path] and brings it in line with the dictionary
  /// file returned by [loadJson].
  static Future<Database> open(
    DatabaseFactory factory,
    String path, {
    required Future<String> Function() loadJson,
  }) async {
    final database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onCreate: (database, _) => _create(database),
        onUpgrade: (database, _, _) => _recreate(database),
        onDowngrade: (database, _, _) => _recreate(database),
      ),
    );
    await sync(database, await loadJson());

    return database;
  }

  /// Rebuilds the tables from [json] unless its version is already stored.
  /// Returns whether it rebuilt. The file is decoded off the UI isolate.
  static Future<bool> sync(Database database, String json) async {
    final version = DictionaryJson.peekVersion(json);
    if (version != null && version == await storedVersion(database)) {
      return false;
    }
    final data = await Isolate.run(() => DictionaryJson.decode(json));
    await rebuild(database, data);

    return true;
  }

  /// Version of the dictionary file the tables were built from, or `null`
  /// for an empty database.
  static Future<int?> storedVersion(DatabaseExecutor database) async {
    final rows = await database.query(
      'meta',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['version'],
    );

    return rows.isEmpty ? null : int.tryParse(rows.first['value']! as String);
  }

  /// Replaces the whole contents with [data] in one transaction.
  static Future<void> rebuild(Database database, DictionaryData data) =>
      database.transaction((txn) async {
        final batch = txn.batch();
        _tables.forEach(batch.delete);
        _insert(batch, data);
        await batch.commit(noResult: true);
      });

  static void _insert(Batch batch, DictionaryData data) {
    for (final category in data.categories) {
      batch.insert('categories', {
        'id': category.id,
        'title': category.title,
        'sort_order': category.sortOrder,
        'group_title': category.groupTitle,
      });
    }
    for (final word in data.words) {
      batch.insert('words', WordRows.toRow(word));
      for (final (position, categoryId) in word.categoryIds.indexed) {
        batch.insert('word_categories', {
          'word_id': word.id,
          'category_id': categoryId,
          'position': position,
        });
      }
    }
    _insertFormSentences(batch, data.formSentences);
    batch.insert('meta', {'key': 'version', 'value': '${data.version}'});
  }

  static void _insertFormSentences(
    Batch batch,
    Map<String, List<FormSentence>> sentences,
  ) {
    for (final MapEntry(key: wordId, value: list) in sentences.entries) {
      final json = DictionaryJson.formSentencesToJson(list);
      for (final (position, sentence) in json.indexed) {
        batch.insert('form_sentences', {
          'word_id': wordId,
          'position': position,
          'sentence': jsonEncode(sentence),
        });
      }
    }
  }

  static Future<void> _create(Database database) async {
    final batch = database.batch();
    _createStatements.forEach(batch.execute);
    await batch.commit(noResult: true);
  }

  static Future<void> _recreate(Database database) async {
    final batch = database.batch();
    _tables
        .map((table) => 'DROP TABLE IF EXISTS $table')
        .forEach(batch.execute);
    _createStatements.forEach(batch.execute);
    await batch.commit(noResult: true);
  }
}

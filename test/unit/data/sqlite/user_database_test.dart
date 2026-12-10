import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/sqlite/user_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'sqlite_test_databases.dart';

const _first = ['CREATE TABLE notes (id TEXT PRIMARY KEY, text TEXT NOT NULL)'];

const _second = [
  'ALTER TABLE notes ADD COLUMN pinned INTEGER NOT NULL DEFAULT 0',
  'CREATE TABLE tags (id TEXT PRIMARY KEY)',
];

void main() {
  late SqliteTestDatabases databases;

  setUp(() async => databases = await SqliteTestDatabases.create());

  tearDown(() => databases.dispose());

  test('a new user database has the current layout', () async {
    final database = await databases.openUser();

    expect(await database.getVersion(), UserSchema.version);
    final tables = await database.query(
      'sqlite_master',
      columns: ['name'],
      where: "type = 'table'",
    );
    expect(tables.map((row) => row['name']), {
      'card_progress',
      'form_progress',
      'answer_log',
      'settings',
      'custom_words',
      'custom_word_categories',
      'custom_categories',
      'category_memberships',
      'word_edits',
      'hidden_words',
      'error_reports',
    });
  });

  test('the form migration keeps the progress of words', () async {
    final old = await databases.openUser(
      migrations: UserSchema.migrations.take(1).toList(),
    );
    final card = {
      'word_id': 'voda',
      'direction': 'production',
      'state': 'reviewing',
      'review_number': 2,
      'ease': 2.5,
      'interval_us': 10,
      'due_at_us': 20,
      'last_answered_at_us': 5,
    };
    final entry = {
      'id': 1,
      'at_us': 5,
      'word_id': 'voda',
      'direction': 'production',
      'phase': 'review',
      'knew': 1,
      'interval_before_us': null,
      'interval_after_us': 10,
      'state_before': 'reviewing',
      'state_after': 'reviewing',
    };
    await old.insert('card_progress', card);
    await old.insert('answer_log', entry);
    await databases.close(old);

    final database = await databases.openUser();

    expect(await database.query('card_progress'), [card]);
    expect(await database.query('answer_log'), [
      {...entry, 'form': null},
    ]);
    expect(await database.query('form_progress'), isEmpty);
  });

  test('the answer log is indexed by time', () async {
    final database = await databases.openUser();

    final indexes = await database.rawQuery("PRAGMA index_list('answer_log')");

    expect(indexes.map((row) => row['name']), contains('answer_log_at'));
  });

  test('an older database runs only the missing migrations', () async {
    final old = await databases.openUser(migrations: [_first]);
    await old.insert('notes', {'id': 'a', 'text': 'kept'});
    await databases.close(old);

    final database = await databases.openUser(migrations: [_first, _second]);

    expect(await database.getVersion(), 2);
    expect(await database.query('notes'), [
      {'id': 'a', 'text': 'kept', 'pinned': 0},
    ]);
    expect(await database.query('tags'), isEmpty);
  });

  test('a new database runs every migration', () async {
    final database = await databases.openUser(migrations: [_first, _second]);

    await database.insert('notes', {'id': 'b', 'text': 'x', 'pinned': 1});

    expect(await database.getVersion(), 2);
  });
}

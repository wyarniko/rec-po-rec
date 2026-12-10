import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/dictionary_database.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_dictionary_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_progress_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_user_content_repository.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';

import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fixtures.dart';
import 'sqlite_test_databases.dart';

const _nextVersion = DictionaryData(
  version: 4,
  categories: [firstWords],
  words: [voda],
);

Future<List<String>> _wordIds(Database database) async {
  final words = await SqliteDictionaryRepository(database).words();

  return [for (final word in words) word.id];
}

void main() {
  late SqliteTestDatabases databases;

  setUp(() async => databases = await SqliteTestDatabases.create());

  tearDown(() => databases.dispose());

  test(
    'a new database is built from the file and records its version',
    () async {
      final database = await databases.openDictionary(sampleDictionary);

      expect(await DictionaryDatabase.storedVersion(database), 3);
      expect(await _wordIds(database), [
        'voda',
        'pisati',
        'napisati',
        'ponos',
        'dobar-dan',
      ]);
    },
  );

  test('the same version is not rebuilt', () async {
    final database = await databases.openDictionary(sampleDictionary);
    await database.delete('words', where: 'id = ?', whereArgs: ['ponos']);

    final rebuilt = await DictionaryDatabase.sync(
      database,
      DictionaryJson.encode(sampleDictionary),
    );

    expect(rebuilt, isFalse);
    expect(await _wordIds(database), isNot(contains('ponos')));
  });

  test('a new version replaces the whole dictionary', () async {
    final first = await databases.openDictionary(sampleDictionary);
    await databases.close(first);

    final second = await databases.openDictionary(_nextVersion);

    final repository = SqliteDictionaryRepository(second);
    expect(await DictionaryDatabase.storedVersion(second), 4);
    expect(await _wordIds(second), ['voda']);
    expect((await repository.categories()).map((category) => category.id), [
      'first-words',
    ]);
  });

  test('rebuilding the dictionary leaves the user database alone', () async {
    final dictionary = await databases.openDictionary(sampleDictionary);
    final user = await databases.openUser();
    const card = CardProgress(
      key: CardKey('ponos', Direction.production),
      state: LearningState.learning,
    );
    await SqliteProgressRepository(user).save([card]);
    await SqliteUserContentRepository(user)
        .saveEdit(const WordEdit(wordId: 'ponos', translation: 'гордость!'));
    await databases.close(dictionary);

    final rebuilt = await databases.openDictionary(_nextVersion);

    expect(await _wordIds(rebuilt), ['voda']);
    expect(await SqliteProgressRepository(user).allProgress(), {
      card.key: card,
    });
    expect(
      (await SqliteUserContentRepository(user).edits())['ponos']!.translation,
      'гордость!',
    );
  });

  test('a broken file throws and keeps the previous dictionary', () async {
    final database = await databases.openDictionary(sampleDictionary);
    final broken = DictionaryJson.encode(_nextVersion)
        .replaceFirst('"translation": "вода"', '"translation": 5');

    await expectLater(
      DictionaryDatabase.sync(database, broken),
      throwsFormatException,
    );
    expect(await DictionaryDatabase.storedVersion(database), 3);
    expect(await _wordIds(database), hasLength(5));
  });

  test('a database with another table layout is recreated', () async {
    final stale = await databases.factory.openDatabase(
      databases.dictionaryPath,
      options: OpenDatabaseOptions(
        version: DictionaryDatabase.schemaVersion + 1,
        onCreate: (database, _) =>
            database.execute('CREATE TABLE words (id TEXT, junk TEXT)'),
      ),
    );
    await stale.close();

    final database = await databases.openDictionary(sampleDictionary);

    expect(await DictionaryDatabase.storedVersion(database), 3);
    expect(await _wordIds(database), hasLength(5));
  });

  test('a database without form sentences gets them on upgrade', () async {
    final old = await databases.factory.openDatabase(
      databases.dictionaryPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, _) async {
          await database.execute(
            'CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT)',
          );
          await database.insert('meta', {'key': 'version', 'value': '3'});
        },
      ),
    );
    await old.close();

    final database = await databases.openDictionary(sampleDictionary);

    expect(await database.query('form_sentences'), hasLength(2));
  });
}

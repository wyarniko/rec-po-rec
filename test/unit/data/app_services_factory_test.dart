import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' show join;
import 'package:rec_po_rec/app/app_services.dart';
import 'package:rec_po_rec/data/app_services_factory.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/dictionary_database.dart';
import 'package:rec_po_rec/data/sqlite/user_database.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fixtures.dart';

void main() {
  late Directory directory;

  setUpAll(sqfliteFfiInit);

  setUp(
    () async =>
        directory = await Directory.systemTemp.createTemp('rec_po_rec_app_'),
  );

  tearDown(() async {
    for (final name in [DictionaryDatabase.fileName, UserDatabase.fileName]) {
      // The same path returns the instance openAppServices opened.
      final database = await databaseFactoryFfi.openDatabase(
        join(directory.path, name),
      );
      await database.close();
    }
    await directory.delete(recursive: true);
  });

  Future<AppServices> open(DictionaryData data) => openAppServices(
    databaseFactory: databaseFactoryFfi,
    directory: directory.path,
    loadDictionaryJson: () async => DictionaryJson.encode(data),
  );

  test('creates both database files and serves the dictionary', () async {
    final services = await open(sampleDictionary);

    expectSameWords(await services.dictionary.words(), sampleDictionary.words);
    expect(File(join(directory.path, 'dictionary.db')).existsSync(), isTrue);
    expect(File(join(directory.path, 'user.db')).existsSync(), isTrue);
  });

  test('a new dictionary version keeps user data', () async {
    final first = await open(sampleDictionary);
    await first.settings.save(const AppSettings(dailyGoal: 20));
    await first.userContent.setHidden('ponos', hidden: true);
    await first.userContent.saveEdit(
      const WordEdit(wordId: 'voda', translation: 'водичка'),
    );

    final second = await open(
      const DictionaryData(version: 9, categories: [], words: [voda]),
    );

    expectSameWords(await second.dictionary.words(), [voda]);
    expect((await second.settings.load()).dailyGoal, 20);
    expect(await second.userContent.hiddenWordIds(), {'ponos'});
    expect((await second.userContent.edits()).keys, ['voda']);
  });
}

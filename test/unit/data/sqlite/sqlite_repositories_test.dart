import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_dictionary_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_progress_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_settings_repository.dart';
import 'package:rec_po_rec/data/sqlite/sqlite_user_content_repository.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import '../contracts/dictionary_repository_contract.dart';
import '../contracts/progress_repository_contract.dart';
import '../contracts/settings_repository_contract.dart';
import '../contracts/user_content_repository_contract.dart';
import 'sqlite_test_databases.dart';

void main() {
  late SqliteTestDatabases databases;

  setUp(() async => databases = await SqliteTestDatabases.create());

  tearDown(() => databases.dispose());

  group('SqliteDictionaryRepository', () {
    dictionaryRepositoryContract(
      (data) async =>
          SqliteDictionaryRepository(await databases.openDictionary(data)),
    );
  });

  group('SqliteProgressRepository', () {
    progressRepositoryContract(
      () async => SqliteProgressRepository(await databases.openUser()),
    );

    test('progress and the log survive closing the database', () async {
      const key = CardKey('voda', Direction.production);
      final card = CardProgress(
        key: key,
        state: LearningState.learning,
        lastAnsweredAt: DateTime(2026, 3, 1, 9, 0, 0, 0, 1),
      );
      final first = await databases.openUser();
      await SqliteProgressRepository(first).save(
        [card],
        log: [
          AnswerLogEntry(
            at: card.lastAnsweredAt!,
            card: key,
            phase: LearningPhase.selection,
            knew: false,
          ),
        ],
      );
      await databases.close(first);

      final reopened = SqliteProgressRepository(await databases.openUser());

      expect(await reopened.allProgress(), {key: card});
      expect((await reopened.logSince(card.lastAnsweredAt!)).single.card, key);
    });
  });

  group('SqliteSettingsRepository', () {
    settingsRepositoryContract(
      () async => SqliteSettingsRepository(await databases.openUser()),
    );

    test('settings survive closing the database', () async {
      final first = await databases.openUser();
      await SqliteSettingsRepository(first).save(changedSettings);
      await databases.close(first);

      final reopened = await databases.openUser();

      expect(
        settingsFields(await SqliteSettingsRepository(reopened).load()),
        settingsFields(changedSettings),
      );
    });
  });

  group('SqliteUserContentRepository', () {
    userContentRepositoryContract(
      () async => SqliteUserContentRepository(await databases.openUser()),
    );
  });
}

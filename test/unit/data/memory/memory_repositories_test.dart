import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/data/memory/memory_dictionary_repository.dart';
import 'package:rec_po_rec/data/memory/memory_progress_repository.dart';
import 'package:rec_po_rec/data/memory/memory_settings_repository.dart';
import 'package:rec_po_rec/data/memory/memory_user_content_repository.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

import '../contracts/dictionary_repository_contract.dart';
import '../contracts/progress_repository_contract.dart';
import '../contracts/settings_repository_contract.dart';
import '../contracts/user_content_repository_contract.dart';
import '../fixtures.dart';

class _FixedClock implements Clock {
  const new(this._now);

  final DateTime _now;

  @override
  DateTime now() => _now;
}

void main() {
  group('MemoryDictionaryRepository', () {
    dictionaryRepositoryContract(
      (data) async => MemoryDictionaryRepository(
        words: data.words,
        categories: data.categories,
        formSentences: data.formSentences,
      ),
    );
  });

  group('MemoryProgressRepository', () {
    progressRepositoryContract(() async => MemoryProgressRepository());
  });

  group('MemorySettingsRepository', () {
    settingsRepositoryContract(() async => MemorySettingsRepository());

    test('starts from the given settings', () async {
      final repository = MemorySettingsRepository(changedSettings);

      expect(
        settingsFields(await repository.load()),
        settingsFields(changedSettings),
      );
    });
  });

  group('MemoryUserContentRepository', () {
    userContentRepositoryContract(() async => MemoryUserContentRepository());
  });

  group('memoryAppServices', () {
    test('serves the given dictionary, settings and clock', () async {
      final now = DateTime(2026, 3);
      final services = memoryAppServices(
        words: sampleDictionary.words,
        categories: sampleDictionary.categories,
        settings: const AppSettings(dailyGoal: 3),
        clock: _FixedClock(now),
      );

      expectSameWords(
        await services.dictionary.words(),
        sampleDictionary.words,
      );
      expect(await services.dictionary.categories(), hasLength(3));
      expect((await services.settings.load()).dailyGoal, 3);
      expect(await services.progress.allProgress(), isEmpty);
      expect(await services.userContent.customWords(), isEmpty);
      expect(services.clock.now(), now);
    });

    test('starts empty by default', () async {
      final services = memoryAppServices();

      expect(await services.dictionary.words(), isEmpty);
      expect(
        settingsFields(await services.settings.load()),
        settingsFields(const AppSettings()),
      );
    });
  });
}

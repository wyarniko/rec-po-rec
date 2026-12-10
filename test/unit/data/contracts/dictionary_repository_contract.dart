import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/repository/dictionary_repository.dart';

import '../fixtures.dart';

/// Behaviour every [DictionaryRepository] shares; [create] builds one over
/// the given dictionary.
void dictionaryRepositoryContract(
  Future<DictionaryRepository> Function(DictionaryData data) create,
) {
  group('DictionaryRepository contract', () {
    test('lists categories by sort order with all fields', () async {
      final repository = await create(sampleDictionary);

      final categories = await repository.categories();

      expect(categories.map(categoryFields), [
        categoryFields(firstWords),
        categoryFields(verbs),
        categoryFields(falseFriends),
      ]);
    });

    test('lists words in the given order with every field', () async {
      final repository = await create(sampleDictionary);

      expectSameWords(await repository.words(), sampleDictionary.words);
    });

    test('keeps the order of category ids of a word', () async {
      final repository = await create(sampleDictionary);

      final words = await repository.words();

      expect(words.firstWhere((word) => word.id == 'pisati').categoryIds, [
        'basic-verbs',
        'first-words',
      ]);
    });

    test('lists form sentences by word, in file order', () async {
      final repository = await create(sampleDictionary);

      expect(await repository.formSentences(), sampleDictionary.formSentences);
    });

    test('keeps equal sort orders in the given order', () async {
      final repository = await create(
        DictionaryData(
          version: 1,
          categories: [
            for (final id in ['b', 'a', 'c'])
              Category(id: id, title: id, sortOrder: 5),
          ],
          words: const [],
        ),
      );

      final categories = await repository.categories();

      expect(categories.map((category) => category.id), ['b', 'a', 'c']);
    });
  });
}

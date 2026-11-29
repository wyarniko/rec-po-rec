import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_asset.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Letters with a syllable of their own (`r` is syllabic in Serbian).
const _vowels = 'aeiour';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late String json;
  late DictionaryData data;

  setUpAll(() async {
    json = await DictionaryAsset.load();
    data = DictionaryJson.decode(json);
  });

  Word word(String id) => data.words.singleWhere((word) => word.id == id);

  List<String> idsIn(String categoryId) => [
    for (final word in data.words)
      if (word.categoryIds.contains(categoryId)) word.id,
  ];

  group('the shipped dictionary file', () {
    test('passes through the codec without losing anything', () {
      expect(jsonDecode(DictionaryJson.encode(data)), jsonDecode(json));
      expect(DictionaryJson.peekVersion(json), data.version);
    });

    test('has its categories in order, the first ones first', () {
      final ids = [for (final category in data.categories) category.id];

      expect(ids.take(2), ['first-words', 'letters']);
      expect(ids, contains('false-friends'));
      final orders = [
        for (final category in data.categories) category.sortOrder,
      ];
      expect(orders, [...orders]..sort());
    });

    test('has about a thousand words and no empty category', () {
      expect(data.words.length, greaterThanOrEqualTo(1000));
      for (final category in data.categories) {
        expect(idsIn(category.id), isNotEmpty, reason: category.id);
      }
    });

    test('has the categories ticked on onboarding', () {
      final ids = {for (final category in data.categories) category.id};

      expect(ids, containsAll(AppSettings.defaultCategoryIds));
    });

    test('is consistent', () {
      final categoryIds = {for (final category in data.categories) category.id};
      final wordIds = [for (final word in data.words) word.id];

      expect(wordIds.toSet(), hasLength(wordIds.length));
      for (final word in data.words) {
        expect(word.categoryIds, isNotEmpty, reason: word.id);
        expect(categoryIds, containsAll(word.categoryIds), reason: word.id);
        expect(
          data.sources[word.id]?['translation'],
          isNotNull,
          reason: word.id,
        );
        if (word.stressIndex case final index?) {
          expect(_vowels, contains(word.serbian[index]), reason: word.id);
        }
        if (word.aspectPairId case final pairId?) {
          expect(wordIds, contains(pairId), reason: word.id);
          expect(
            data.words.singleWhere((other) => other.id == pairId).aspectPairId,
            word.id,
          );
        }
      }
    });
  });

  group('the words of the first demo build keep their data', () {
    test('first words', () {
      expect(idsIn('first-words'), containsAll(['voda', 'ruka', 'injekcija']));
      expect(word('voda').translation, 'вода');
      expect(word('voda').gender, Gender.feminine);
      expect(word('voda').stressIndex, 1);
      expect(word('ruka').translation, 'рука');
      expect(word('ruka').stressIndex, 1);
      expect(word('injekcija').translation, 'укол');
    });

    test('false friends', () {
      expect(
        idsIn('false-friends'),
        containsAll(['ponos', 'slovo', 'stolica']),
      );
      expect(
        [
          for (final id in ['ponos', 'slovo', 'stolica']) word(id).translation,
        ],
        ['гордость', 'буква', 'стул'],
      );
      expect(
        data.words.where((word) => word.isFalseFriend).map((word) => word.id),
        unorderedEquals(idsIn('false-friends')),
      );
    });

    test('the aspect pair', () {
      expect(idsIn('basic-verbs'), containsAll(['pisati', 'napisati']));
      expect(word('pisati').aspect, Aspect.imperfective);
      expect(word('pisati').aspectPairId, 'napisati');
      expect(word('napisati').aspect, Aspect.perfective);
      expect(word('napisati').aspectPairId, 'pisati');
    });

    test('the greeting is a phrase', () {
      expect(idsIn('greetings'), contains('dobar-dan'));
      expect(word('dobar-dan').serbian, 'Dobar dan');
      expect(word('dobar-dan').translation, 'Добрый день');
      expect(word('dobar-dan').isPhrase, isTrue);
    });

    test('letters: one card per letter missing in Russian', () {
      final letters = [for (final id in idsIn('letters')) word(id)];

      expect(letters.map((letter) => letter.serbian), [
        'č', 'ć', 'dž', 'đ', 'j', 'lj', 'nj', 'š', 'ž', //
      ]);
      expect(letters.every((letter) => letter.isPhrase), isTrue);
      expect(word('letter-lj').translation, 'ль');
    });

    test('words that can be shown have a shipped photo', () {
      final withPhotos = {
        for (final word in data.words)
          if (word.imageAsset != null) word.id: word.imageAsset,
      };

      expect(withPhotos.keys, containsAll(['voda', 'ruka', 'injekcija']));
      for (final path in withPhotos.values) {
        expect(path, startsWith('assets/images/words/'));
        expect(File(path!).existsSync(), isTrue, reason: path);
      }
    });
  });

  group('the content follows docs/product/dictionary.md', () {
    test('examples: at most three, at most eight words, in Latin', () {
      for (final word in data.words) {
        expect(word.examples.length, lessThanOrEqualTo(3), reason: word.id);
        for (final example in word.examples) {
          // Numbers are not words: «u 9, a zatvara u 15» has six.
          final words = RegExp(
            r'\p{L}+',
            unicode: true,
          ).allMatches(example.serbian);
          expect(words.length, lessThanOrEqualTo(8), reason: example.serbian);
          expect(_hasCyrillic(example.serbian), isFalse, reason: word.id);
          expect(example.russian, isNotEmpty, reason: word.id);
        }
      }
    });

    test('forms are in Latin', () {
      for (final word in data.words) {
        for (final table in word.forms) {
          for (final row in table.rows) {
            for (final value in row.values) {
              expect(_hasCyrillic(value), isFalse, reason: word.id);
            }
          }
        }
      }
    });

    test('every example names its Tatoeba or Wiktionary source', () {
      for (final word in data.words.where((word) => word.examples.isNotEmpty)) {
        expect(data.sources[word.id]?['examples'], isNotNull, reason: word.id);
      }
    });
  });
}

bool _hasCyrillic(String text) =>
    text.runes.any((rune) => rune >= 0x0400 && rune <= 0x04FF);

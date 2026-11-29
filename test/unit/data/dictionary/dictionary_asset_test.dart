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

    test('has the categories from simple to hard', () {
      expect(data.categories.map((category) => category.title), [
        'Первые слова',
        'Буквы',
        'Приветствия и вежливость',
        'Числа и время',
        'Еда и магазин',
        'Дом и аренда',
        'Базовые глаголы',
        'Ложные друзья',
      ]);
      final orders = [
        for (final category in data.categories) category.sortOrder,
      ];
      expect(orders, [...orders]..sort());
      expect(
        data.categories.map((category) => category.groupTitle),
        everyElement(isNull),
      );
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

  group('the demo content follows the docs', () {
    test('first words', () {
      expect(idsIn('first-words'), ['voda', 'ruka', 'injekcija']);
      expect(word('voda').translation, 'вода');
      expect(word('voda').gender, Gender.feminine);
      expect(word('voda').stressIndex, 1);
      expect(word('ruka').translation, 'рука');
      expect(word('ruka').stressIndex, 1);
      expect(word('injekcija').translation, 'укол');
      expect(word('injekcija').isTranslationUnverified, isTrue);
    });

    test('false friends', () {
      expect(idsIn('false-friends'), ['ponos', 'slovo', 'stolica']);
      expect(
        [for (final id in idsIn('false-friends')) word(id).translation],
        ['гордость', 'буква', 'стул'],
      );
      expect(
        [for (final id in idsIn('false-friends')) word(id).gender],
        [Gender.masculine, Gender.neuter, Gender.feminine],
      );
      expect(
        data.words.where((word) => word.isFalseFriend).map((word) => word.id),
        idsIn('false-friends'),
      );
    });

    test('the aspect pair', () {
      expect(idsIn('basic-verbs'), ['pisati', 'napisati']);
      expect(word('pisati').aspect, Aspect.imperfective);
      expect(word('pisati').aspectPairId, 'napisati');
      expect(word('napisati').aspect, Aspect.perfective);
      expect(word('napisati').aspectPairId, 'pisati');
    });

    test('the greeting is a phrase', () {
      expect(idsIn('greetings'), ['dobar-dan']);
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

    test('demo words have no forms or examples', () {
      for (final word in data.words) {
        expect(word.forms, isEmpty, reason: word.id);
        expect(word.examples, isEmpty, reason: word.id);
      }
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

    test('empty categories wait for the dictionary', () {
      for (final id in ['numbers-time', 'food-shop', 'home-rent']) {
        expect(idsIn(id), isEmpty, reason: id);
      }
    });
  });
}

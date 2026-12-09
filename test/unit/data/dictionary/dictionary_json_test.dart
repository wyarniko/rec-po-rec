import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';

import '../fixtures.dart';

Map<String, Object?> _minimalWord([Map<String, Object?> extra = const {}]) => {
  'id': 'voda',
  'serbian': 'voda',
  'translation': 'вода',
  'rank': 1,
  ...extra,
};

String _dictionary(List<Map<String, Object?>> words) =>
    jsonEncode({'version': 1, 'categories': const <Object>[], 'words': words});

Matcher _formatError(String part) =>
    isA<FormatException>().having((e) => e.message, 'message', contains(part));

void main() {
  group('decode', () {
    test('reads every field of a word', () {
      final data = DictionaryJson.decode(
        DictionaryJson.encode(sampleDictionary),
      );

      expectSameWords(data.words, sampleDictionary.words);
      expect(data.version, 3);
      expect(data.sources, {
        'voda': {'translation': 'source A'},
        'pisati': isEmpty,
        'napisati': isEmpty,
        'ponos': isEmpty,
        'dobar-dan': isEmpty,
      });
    });

    test('reads categories with their group', () {
      final data = DictionaryJson.decode(
        DictionaryJson.encode(sampleDictionary),
      );

      expect(data.categories.map(categoryFields), [
        for (final category in sampleDictionary.categories)
          categoryFields(category),
      ]);
    });

    test('optional fields may be absent or null', () {
      final data = DictionaryJson.decode(
        _dictionary([
          _minimalWord(),
          _minimalWord({
            'id': 'ruka',
            'pos': null,
            'forms': null,
            'sources': null,
          }),
        ]),
      );

      final word = data.words.first;
      expect(word.partOfSpeech, isNull);
      expect(word.isPhrase, isTrue);
      expect(word.forms, isEmpty);
      expect(word.examples, isEmpty);
      expect(word.categoryIds, isEmpty);
      expect(word.isFalseFriend, isFalse);
      expect(word.isTranslationUnverified, isFalse);
      expect(data.sources['ruka'], isEmpty);
    });

    test('reads the form sentences of a word, with their cells', () {
      final data = DictionaryJson.decode(
        _dictionary([
          _minimalWord({
            'formSentences': [
              {
                'form': 'vode',
                'cells': [
                  [0, 1, 0],
                  [0, 0, 1],
                ],
                'serbian': 'Nemamo vode.',
                'russian': 'У нас нет воды.',
              },
            ],
          }),
          _minimalWord({'id': 'ruka'}),
        ]),
      );

      expect(data.formSentences, {
        'voda': const [
          FormSentence(
            form: 'vode',
            cells: [
              FormCell(table: 0, row: 1, column: 0),
              FormCell(table: 0, row: 0, column: 1),
            ],
            serbian: 'Nemamo vode.',
            russian: 'У нас нет воды.',
          ),
        ],
      });
    });

    test('reads enums by their Dart names', () {
      final word = DictionaryJson.wordFromJson(
        _minimalWord({
          'pos': 'verb',
          'aspect': 'perfective',
          'gender': 'neuter',
        }),
      );

      expect(word.partOfSpeech, PartOfSpeech.verb);
      expect(word.aspect, Aspect.perfective);
      expect(word.gender, Gender.neuter);
    });
  });

  group('decode rejects', () {
    test('a missing required field, naming the word', () {
      final json = _dictionary([
        {'id': 'ruka', 'serbian': 'ruka', 'rank': 2},
      ]);

      expect(
        () => DictionaryJson.decode(json),
        throwsA(_formatError('word ruka: "translation"')),
      );
    });

    test('an unknown part of speech', () {
      expect(
        () => DictionaryJson.wordFromJson(_minimalWord({'pos': 'noon'})),
        throwsA(_formatError('unknown "pos" value "noon"')),
      );
    });

    test('a value of the wrong type', () {
      expect(
        () => DictionaryJson.wordFromJson(_minimalWord({'rank': '1'})),
        throwsA(_formatError('"rank"')),
      );
      expect(
        () => DictionaryJson.wordFromJson(
          _minimalWord({
            'categories': ['first-words', 3],
          }),
        ),
        throwsA(_formatError('"categories" must hold strings')),
      );
      expect(
        () => DictionaryJson.wordFromJson(
          _minimalWord({
            'forms': [
              {'title': 'x', 'columns': <Object>[], 'rows': 'none'},
            ],
          }),
        ),
        throwsFormatException,
      );
    });

    test('a form sentence cell that is not three indices', () {
      final json = _dictionary([
        _minimalWord({
          'formSentences': [
            {
              'form': 'vode',
              'cells': [
                [0, 1],
              ],
              'serbian': 'Nemamo vode.',
              'russian': 'У нас нет воды.',
            },
          ],
        }),
      ]);

      expect(
        () => DictionaryJson.decode(json),
        throwsA(_formatError('a cell must be [table, row, column]')),
      );
    });

    test('a file that is not a JSON object', () {
      expect(() => DictionaryJson.decode('[]'), throwsFormatException);
      expect(() => DictionaryJson.decode('{'), throwsFormatException);
    });
  });

  group('encode', () {
    test('writes the documented field names', () {
      final json = DictionaryJson.wordToJson(
        pisati,
        sources: const {'translation': 'source B'},
      );

      expect(json, {
        'id': 'pisati',
        'serbian': 'pisati',
        'translation': 'писать',
        'rank': 5,
        'pos': 'verb',
        'gender': null,
        'aspect': 'imperfective',
        'pair': 'napisati',
        'firstPerson': 'abc',
        'stress': null,
        'forms': isEmpty,
        'examples': isEmpty,
        'formSentences': isEmpty,
        'image': null,
        'falseFriend': false,
        'unverified': false,
        'categories': ['basic-verbs', 'first-words'],
        'sources': {'translation': 'source B'},
      });
      expect(DictionaryJson.categoryToJson(falseFriends), {
        'id': 'false-friends',
        'title': 'Ложные друзья',
        'sortOrder': 80,
        'group': 'Группа',
      });
    });

    test('form sentences survive a round trip', () {
      const sentence = FormSentence(
        form: 'pišem',
        cells: [FormCell(table: 0, row: 0, column: 0)],
        serbian: 'Pišem pismo.',
        russian: 'Я пишу письмо.',
      );
      const data = DictionaryData(
        version: 1,
        categories: [],
        words: [pisati],
        formSentences: {
          'pisati': [sentence],
        },
      );

      final decoded = DictionaryJson.decode(DictionaryJson.encode(data));

      expect(decoded.formSentences, data.formSentences);
    });

    test('a category survives a round trip', () {
      const category = Category(id: 'x', title: 'Икс', sortOrder: 3);

      final decoded = DictionaryJson.categoryFromJson(
        DictionaryJson.categoryToJson(category),
      );

      expect(categoryFields(decoded), categoryFields(category));
    });
  });

  group('peekVersion', () {
    test('reads the version without decoding the words', () {
      expect(
        DictionaryJson.peekVersion(DictionaryJson.encode(sampleDictionary)),
        3,
      );
      expect(DictionaryJson.peekVersion('{"version" : 12, "words": ['), 12);
    });

    test('is null when there is no version', () {
      expect(DictionaryJson.peekVersion('{"words": []}'), isNull);
    });
  });
}

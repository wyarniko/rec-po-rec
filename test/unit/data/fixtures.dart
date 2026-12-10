import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

// Serbian text in tests: only words from the docs and artificial strings
// (AGENTS.md).

const firstWords = Category(
  id: 'first-words',
  title: 'Первые слова',
  sortOrder: 10,
);

const verbs = Category(
  id: 'basic-verbs',
  title: 'Базовые глаголы',
  sortOrder: 70,
);

const falseFriends = Category(
  id: 'false-friends',
  title: 'Ложные друзья',
  sortOrder: 80,
  groupTitle: 'Группа',
);

const voda = Word(
  id: 'voda',
  serbian: 'voda',
  translation: 'вода',
  frequencyRank: 1,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  stressIndex: 1,
  forms: [
    FormTable(
      title: 'Падежи',
      columns: ['ед. ч.', 'мн. ч.'],
      rows: [
        FormRow(label: 'им.', values: ['voda', 'abc']),
        FormRow(label: 'род.', values: ['', 'xyz']),
      ],
    ),
  ],
  examples: [Example(serbian: 'abc voda', russian: 'абв вода')],
  imageAsset: 'assets/images/voda.webp',
  categoryIds: ['first-words'],
);

const pisati = Word(
  id: 'pisati',
  serbian: 'pisati',
  translation: 'писать',
  frequencyRank: 5,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.imperfective,
  aspectPairId: 'napisati',
  firstPerson: 'abc',
  categoryIds: ['basic-verbs', 'first-words'],
);

const napisati = Word(
  id: 'napisati',
  serbian: 'napisati',
  translation: 'написать',
  frequencyRank: 6,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.perfective,
  aspectPairId: 'pisati',
  categoryIds: ['basic-verbs'],
);

const ponos = Word(
  id: 'ponos',
  serbian: 'ponos',
  translation: 'гордость',
  frequencyRank: 7,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.masculine,
  isFalseFriend: true,
  isTranslationUnverified: true,
  categoryIds: ['false-friends'],
);

const dobarDan = Word(
  id: 'dobar-dan',
  serbian: 'Dobar dan',
  translation: 'Добрый день',
  frequencyRank: 4,
);

/// A small dictionary; categories deliberately out of order.
const sampleDictionary = DictionaryData(
  version: 3,
  categories: [verbs, firstWords, falseFriends],
  words: [voda, pisati, napisati, ponos, dobarDan],
  sources: {
    'voda': {'translation': 'source A'},
  },
  formSentences: {
    'voda': [
      FormSentence(
        form: 'xyz',
        cells: [FormCell(table: 0, row: 1, column: 1)],
        serbian: 'Abc xyz.',
        russian: 'Абв вод.',
      ),
      FormSentence(
        form: 'abc',
        cells: [
          FormCell(table: 0, row: 0, column: 1),
          FormCell(table: 0, row: 1, column: 1),
        ],
        serbian: 'Abc abc!',
        russian: 'Абв воды!',
      ),
    ],
  },
);

/// Every stored field of [word], for deep comparison (`Word ==` compares
/// ids only).
Map<String, Object?> wordFields(Word word) => {
  ...DictionaryJson.wordToJson(word),
  'isCustom': word.isCustom,
  'isEdited': word.isEdited,
};

void expectSameWords(List<Word> actual, List<Word> expected) {
  expect(actual.map(wordFields).toList(), expected.map(wordFields).toList());
}

/// Fields of a category, for deep comparison (`Category ==` compares ids
/// only).
List<Object?> categoryFields(Category category) => [
  category.id,
  category.title,
  category.sortOrder,
  category.groupTitle,
  category.iconName,
  category.isCustom,
];

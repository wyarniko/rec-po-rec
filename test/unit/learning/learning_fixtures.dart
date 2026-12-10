import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// A fixed moment for tests, in local time.
final t0 = DateTime(2026, 11, 2, 9);

/// Words quoted in the documentation; other tests use [artificialWord].
const voda = Word(
  id: 'voda',
  serbian: 'voda',
  translation: 'вода',
  frequencyRank: 1,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['first-words'],
);

const ruka = Word(
  id: 'ruka',
  serbian: 'ruka',
  translation: 'рука',
  frequencyRank: 2,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['first-words'],
);

const injekcija = Word(
  id: 'injekcija',
  serbian: 'injekcija',
  translation: 'укол',
  frequencyRank: 3,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['first-words'],
  isTranslationUnverified: true,
);

const ponos = Word(
  id: 'ponos',
  serbian: 'ponos',
  translation: 'гордость',
  frequencyRank: 4,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.masculine,
  categoryIds: ['false-friends'],
  isFalseFriend: true,
);

const slovo = Word(
  id: 'slovo',
  serbian: 'slovo',
  translation: 'буква',
  frequencyRank: 5,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.neuter,
  categoryIds: ['false-friends'],
  isFalseFriend: true,
);

const stolica = Word(
  id: 'stolica',
  serbian: 'stolica',
  translation: 'стул',
  frequencyRank: 6,
  partOfSpeech: PartOfSpeech.noun,
  gender: Gender.feminine,
  categoryIds: ['false-friends'],
  isFalseFriend: true,
);

const pisati = Word(
  id: 'pisati',
  serbian: 'pisati',
  translation: 'писать',
  frequencyRank: 7,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.imperfective,
  aspectPairId: 'napisati',
  categoryIds: ['basic-verbs'],
);

const napisati = Word(
  id: 'napisati',
  serbian: 'napisati',
  translation: 'написать',
  frequencyRank: 200,
  partOfSpeech: PartOfSpeech.verb,
  aspect: Aspect.perfective,
  aspectPairId: 'pisati',
  categoryIds: ['basic-verbs'],
);

const dobarDan = Word(
  id: 'dobar-dan',
  serbian: 'Dobar dan',
  translation: 'Добрый день',
  frequencyRank: 8,
  categoryIds: ['greetings'],
);

/// A word with made-up text, for tests that only need many words.
Word artificialWord(
  int number, {
  PartOfSpeech? partOfSpeech = PartOfSpeech.noun,
  List<String> categoryIds = const ['artificial'],
}) {
  return Word(
    id: 'w$number',
    serbian: 'abc$number',
    translation: 'перевод $number',
    frequencyRank: 100 + number,
    partOfSpeech: partOfSpeech,
    categoryIds: categoryIds,
  );
}

List<Word> artificialWords(int count, {int from = 1}) => [
  for (var number = from; number < from + count; number++)
    artificialWord(number),
];

CardKey production(Word word) => CardKey(word.id, Direction.production);

CardKey recognition(Word word) => CardKey(word.id, Direction.recognition);

/// A card on review number [reviewNumber] after [interval], due at
/// [dueAt].
CardProgress reviewingCard(
  CardKey key, {
  required DateTime dueAt,
  int reviewNumber = 1,
  Duration interval = const Duration(minutes: 30),
}) {
  return CardProgress(
    key: key,
    state: LearningState.reviewing,
    reviewNumber: reviewNumber,
    interval: interval,
    dueAt: dueAt,
    lastAnsweredAt: dueAt.subtract(interval),
  );
}

/// A verb with the forms quoted in ADR 0004; other cells are made up.
const biti = Word(
  id: 'biti',
  serbian: 'biti',
  translation: 'быть',
  frequencyRank: 9,
  partOfSpeech: PartOfSpeech.verb,
  categoryIds: ['basic-verbs'],
  forms: [
    FormTable(
      title: 'Настоящее время',
      columns: ['ед. ч.', 'мн. ч.'],
      rows: [
        FormRow(label: '1-е лицо', values: ['jesam, sam', 'smo']),
        FormRow(label: '2-е лицо', values: ['si', 'abc']),
        FormRow(label: '3-е лицо', values: ['je', 'abd']),
      ],
    ),
  ],
);

/// A sentence for [form] of [biti] in [cells] of its table.
FormSentence bitiSentence(
  String form,
  List<(int, int)> cells, {
  String? serbian,
  String russian = 'перевод',
}) => FormSentence(
  form: form,
  cells: [
    for (final (row, column) in cells)
      FormCell(table: 0, row: row, column: column),
  ],
  serbian: serbian ?? 'Gladan $form.',
  russian: russian,
);

/// The form cards of [biti] in table order: sam, smo, si, je.
List<FormCard> bitiForms() => FormCard.allOf(biti, [
  bitiSentence('je', [(2, 0)]),
  bitiSentence('sam', [(0, 0)], russian: 'Я голоден.'),
  bitiSentence('smo', [(0, 1)]),
  bitiSentence('si', [(1, 0)]),
]);

/// A card of [wordId] in [direction] on review with [interval].
CardProgress heldCard(
  String wordId,
  Direction direction, {
  Duration interval = const Duration(days: 5),
}) => reviewingCard(
  CardKey(wordId, direction),
  dueAt: t0.add(interval),
  reviewNumber: 4,
  interval: interval,
);

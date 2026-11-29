import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/choice_options.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import 'learning_fixtures.dart';

void main() {
  final others = [
    for (var i = 1; i <= 10; i++)
      artificialWord(i, categoryIds: const ['other']),
  ];

  final letters = [
    for (final letter in ['lj', 'nj', 'dž', 'š'])
      Word(
        id: 'letter-$letter',
        serbian: letter,
        translation: 'звук $letter',
        frequencyRank: 100,
        categoryIds: const ['letters'],
      ),
  ];

  Set<String> idsOf(List<Word> words) => {for (final word in words) word.id};

  test('four options with the correct one, no duplicates', () {
    final options = choiceOptions(
      correct: voda,
      dictionary: [voda, ruka, injekcija, ...others],
      random: Random(1),
    );

    expect(options, hasLength(4));
    expect(options, contains(voda));
    expect(idsOf(options), hasLength(4));
  });

  test('other options share a category and the part of speech', () {
    final dictionary = [
      voda,
      ruka,
      injekcija,
      artificialWord(1, categoryIds: const ['first-words']),
      // Same category, another part of speech.
      artificialWord(
        2,
        partOfSpeech: PartOfSpeech.verb,
        categoryIds: const ['first-words'],
      ),
      ...others,
    ];

    for (var seed = 0; seed < 10; seed++) {
      final options = choiceOptions(
        correct: voda,
        dictionary: dictionary,
        random: Random(seed),
      );
      expect(idsOf(options), {'voda', 'ruka', 'injekcija', 'w1'});
    }
  });

  test('too few similar words are topped up from the whole dictionary', () {
    final options = choiceOptions(
      correct: voda,
      dictionary: [voda, ruka, ...others],
      random: Random(2),
    );

    expect(options, hasLength(4));
    expect(options, containsAll([voda, ruka]));
  });

  test('phrases go with phrases', () {
    final phrases = [
      for (var i = 20; i < 23; i++)
        artificialWord(i, partOfSpeech: null, categoryIds: const ['greetings']),
    ];
    final options = choiceOptions(
      correct: dobarDan,
      dictionary: [dobarDan, voda, ruka, ...phrases],
      random: Random(3),
    );

    expect(idsOf(options), {dobarDan.id, ...idsOf(phrases)});
  });

  test('no two options read the same', () {
    const sameTranslation = Word(
      id: 'copy',
      serbian: 'abc',
      translation: 'Вода',
      frequencyRank: 50,
      partOfSpeech: PartOfSpeech.noun,
      categoryIds: ['first-words'],
    );
    final options = choiceOptions(
      correct: voda,
      dictionary: [voda, sameTranslation, voda, ruka, ...others],
      random: Random(4),
    );

    expect(options, isNot(contains(sameTranslation)));
    expect(options.where((word) => word == voda), hasLength(1));
  });

  test('a small dictionary gives fewer options', () {
    final options = choiceOptions(
      correct: voda,
      dictionary: [voda, ruka],
      random: Random(5),
    );

    expect(idsOf(options), {'voda', 'ruka'});
  });

  test('verbs are topped up with words before anything else', () {
    final options = choiceOptions(
      correct: pisati,
      dictionary: [pisati, napisati, voda, ruka, dobarDan, ...letters],
      random: Random(3),
    );

    expect(idsOf(options), {'pisati', 'napisati', 'voda', 'ruka'});
  });

  test('letter cards and words never mix', () {
    final words = choiceOptions(
      correct: ruka,
      dictionary: [ruka, voda, ...letters],
      random: Random(4),
    );
    final letterOptions = choiceOptions(
      correct: letters.first,
      dictionary: [voda, ruka, injekcija, ...letters],
      random: Random(4),
    );

    expect(idsOf(words), {'ruka', 'voda'});
    expect(
      letterOptions.every((word) => word.categoryIds.contains('letters')),
      isTrue,
    );
  });

  test('the order comes from the given random', () {
    final dictionary = [voda, ruka, injekcija, ...others];
    List<String> order(int seed) => [
      for (final word in choiceOptions(
        correct: voda,
        dictionary: dictionary,
        random: Random(seed),
      ))
        word.id,
    ];

    expect(order(7), order(7));
    final positions = {
      for (var seed = 0; seed < 20; seed++) order(seed).indexOf('voda'),
    };
    expect(positions.length, greaterThan(1));
  });
}

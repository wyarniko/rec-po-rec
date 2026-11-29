import 'dart:math';

import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Answer options for «выбор из вариантов»: [correct] and up to
/// `count - 1` other words, shuffled with [random].
///
/// Other words come from a category of [correct] with the same part of
/// speech (phrases go with phrases); when there are too few of them, the
/// rest is taken from the whole [dictionary] (`docs/product/learning.md`,
/// «Принято по умолчанию», 2): first words of the same part of speech,
/// then words of the same kind (word or phrase), then any word. Letter
/// cards and words never mix. No two options share an id, a Serbian text
/// or a translation, so every option reads differently in both directions.
/// Fewer options come back only when the dictionary is too small.
List<Word> choiceOptions({
  required Word correct,
  required Iterable<Word> dictionary,
  required Random random,
  int count = 4,
}) {
  final letter = _isLetter(correct);
  final pool = [
    for (final word in dictionary)
      if (_isLetter(word) == letter) word,
  ]..shuffle(random);
  final options = [correct];
  for (final fits in _tiers(correct)) {
    _addDistinct(options, pool.where(fits), count);
  }

  return options..shuffle(random);
}

List<bool Function(Word word)> _tiers(Word correct) => [
  (word) => _isSimilar(word, correct),
  (word) => word.partOfSpeech == correct.partOfSpeech,
  (word) => word.isPhrase == correct.isPhrase,
  (word) => true,
];

bool _isLetter(Word word) => word.categoryIds.contains(Category.lettersId);

bool _isSimilar(Word word, Word correct) =>
    word.partOfSpeech == correct.partOfSpeech &&
    word.categoryIds.any(correct.categoryIds.contains);

void _addDistinct(List<Word> options, Iterable<Word> candidates, int count) {
  for (final candidate in candidates) {
    if (options.length >= count) return;
    if (!options.any((option) => _clashes(option, candidate))) {
      options.add(candidate);
    }
  }
}

bool _clashes(Word option, Word candidate) =>
    option.id == candidate.id ||
    _normalized(option.serbian) == _normalized(candidate.serbian) ||
    _normalized(option.translation) == _normalized(candidate.translation);

String _normalized(String text) => text.trim().toLowerCase();

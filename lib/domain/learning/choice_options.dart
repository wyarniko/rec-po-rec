import 'dart:math';

import 'package:rec_po_rec/domain/model/word.dart';

/// Answer options for «выбор из вариантов»: [correct] and up to
/// `count - 1` other words, shuffled with [random].
///
/// Other words come from a category of [correct] with the same part of
/// speech (phrases go with phrases); when there are too few of them, the
/// rest is taken from the whole [dictionary] (`docs/product/learning.md`,
/// «Принято по умолчанию», 2). No two options share an id, a Serbian text
/// or a translation, so every option reads differently in both directions.
/// Fewer options come back only when the dictionary is too small.
List<Word> choiceOptions({
  required Word correct,
  required Iterable<Word> dictionary,
  required Random random,
  int count = 4,
}) {
  final pool = dictionary.toList()..shuffle(random);
  final options = [correct];
  _addDistinct(options, pool.where((word) => _isSimilar(word, correct)), count);
  _addDistinct(options, pool, count);

  return options..shuffle(random);
}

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

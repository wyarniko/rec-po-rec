import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Grammar of a word without Serbian text: «сущ. · ж. р.», «глагол ·
/// несов. вид». Shown next to the translation, where the aspect pair or the
/// first person would give the answer away. `null` for a phrase.
String? shortGrammar(Word word) {
  final partOfSpeech = word.partOfSpeech;
  if (partOfSpeech == null) return null;

  return [
    GrammarLine.partOfSpeechLabels[partOfSpeech],
    GrammarLine.genderLabels[word.gender],
    GrammarLine.aspectLabels[word.aspect],
  ].nonNulls.join(' · ');
}

/// [shortGrammar] of [word] when it helps to tell the word from another of
/// [dictionary] with the same translation: «дом» is both kuća (ж. р.) and
/// dom (м. р.). `null` when the translation points at one word.
String? tellingGrammar(Word word, Iterable<Word> dictionary) {
  final grammar = shortGrammar(word);
  final meanings = _meanings(word);
  final rivals = dictionary.where(
    (other) => other.id != word.id && _meanings(other).any(meanings.contains),
  );

  return rivals.any((other) => shortGrammar(other) != grammar) ? grammar : null;
}

Set<String> _meanings(Word word) => {
  for (final meaning in word.translation.split(','))
    meaning.trim().toLowerCase(),
};

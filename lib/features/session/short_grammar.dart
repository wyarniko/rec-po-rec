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

import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// State of a word derived from the [cards] of its enabled directions
/// (`docs/product/learning.md`, «Путь слова»):
///
/// 1. a card is learning → learning;
/// 2. all cards are mastered → mastered;
/// 3. all cards are familiar → familiar;
/// 4. all cards are new → new;
/// 5. otherwise → reviewing.
///
/// Pass [CardProgress.fresh] for a card without stored progress, or use
/// [wordStateOf]. No cards at all means a new word.
LearningState wordState(Iterable<CardProgress> cards) {
  final states = {for (final card in cards) card.state};
  if (states.contains(LearningState.learning)) return LearningState.learning;
  if (states.isEmpty) return LearningState.newWord;

  // One state shared by all cards is the word's state (rules 2–4, and
  // reviewing for rule 5); a mix of states is rule 5.
  return states.length == 1 ? states.single : LearningState.reviewing;
}

/// State of the word [wordId] over its cards in [directions], looked up in
/// [progress]; a missing card is new.
LearningState wordStateOf(
  String wordId,
  Iterable<Direction> directions,
  Map<CardKey, CardProgress> progress,
) {
  return wordState([
    for (final direction in directions)
      progress[CardKey(wordId, direction)] ??
          CardProgress.fresh(CardKey(wordId, direction)),
  ]);
}

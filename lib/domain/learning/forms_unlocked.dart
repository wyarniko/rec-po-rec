import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Whether the forms of the word [wordId] are open (ADR 0004, decision 4):
/// its card holds in memory in every one of [directions], the enabled
/// ones. A card holds when it is mastered or on review with an interval of
/// at least [threshold]. A new, familiar or learning card does not: a word
/// reset, dismissed or relearned gives no forms.
bool formsUnlocked(
  String wordId, {
  required Iterable<Direction> directions,
  required Map<CardKey, CardProgress> progress,
  required Duration threshold,
}) {
  final cards = [
    for (final direction in directions) progress[CardKey(wordId, direction)],
  ];

  return cards.isNotEmpty && cards.every((card) => _holds(card, threshold));
}

bool _holds(CardProgress? card, Duration threshold) {
  if (card == null) return false;
  final interval = card.interval;

  return switch (card.state) {
    LearningState.mastered => true,
    LearningState.reviewing => interval != null && interval >= threshold,
    _ => false,
  };
}

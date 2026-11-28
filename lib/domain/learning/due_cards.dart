import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Cards on review whose time has come by [now], the longest waiting first.
///
/// With [mode], only cards of its directions count (the review direction
/// from settings). A card waits while another card of its word is still
/// learning: with both directions a word comes to review only when it is
/// memorized in both. Filtering by category is up to the caller.
List<CardProgress> dueForReview(
  Iterable<CardProgress> cards,
  DateTime now, {
  DirectionMode? mode,
}) {
  final all = cards.toList();
  final learningWords = _learningWordIds(all);

  return [
    for (final card in all)
      if (_isDue(card, now) &&
          !learningWords.contains(card.key.wordId) &&
          _inMode(card.key, mode))
        card,
  ]..sort((first, second) => first.dueAt!.compareTo(second.dueAt!));
}

/// The earliest [CardProgress.dueAt] among cards on review, or `null` when
/// nothing is scheduled. With [after], only times after it count: «повторять
/// нечего, следующие слова появятся в …».
DateTime? nextDueAt(Iterable<CardProgress> cards, {DateTime? after}) {
  DateTime? next;
  for (final card in cards) {
    final dueAt = _scheduledAfter(card, after);
    if (dueAt != null && (next == null || dueAt.isBefore(next))) next = dueAt;
  }

  return next;
}

Set<String> _learningWordIds(Iterable<CardProgress> cards) => {
  for (final card in cards)
    if (card.state == LearningState.learning) card.key.wordId,
};

bool _isDue(CardProgress card, DateTime now) {
  final dueAt = card.dueAt;

  return card.state == LearningState.reviewing &&
      dueAt != null &&
      !dueAt.isAfter(now);
}

bool _inMode(CardKey key, DirectionMode? mode) =>
    mode == null || activeDirections(mode, key.wordId).contains(key.direction);

DateTime? _scheduledAfter(CardProgress card, DateTime? after) {
  final dueAt = card.dueAt;
  if (card.state != LearningState.reviewing || dueAt == null) return null;

  return after == null || dueAt.isAfter(after) ? dueAt : null;
}

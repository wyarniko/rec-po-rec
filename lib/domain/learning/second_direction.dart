import 'package:rec_po_rec/domain/learning/active_directions.dart';
import 'package:rec_po_rec/domain/learning/scheduler.dart';
import 'package:rec_po_rec/domain/learning/scheduler_config.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Cards to add when a direction is enabled later
/// (`docs/product/learning.md`, «Второе направление, включённое позже»).
///
/// Every word memorized in some direction (a card on review or mastered)
/// gets a card on review after one day, without learning, in each enabled
/// direction (see [enabledDirections]) where it has no progress yet.
/// Familiar cards stay familiar. Returns only the new cards, to be saved;
/// call it after the direction settings change.
List<CardProgress> secondDirectionCards(
  Iterable<CardProgress> progress, {
  required AppSettings settings,
  required DateTime now,
}) {
  final byKey = {for (final card in progress) card.key: card};
  final scheduler = Scheduler(SchedulerConfig.fromSettings(settings));

  return [
    for (final wordId in _memorizedWordIds(byKey.values))
      for (final key in _missingKeys(wordId, settings, byKey))
        scheduler.addSecondDirection(CardProgress.fresh(key), now),
  ];
}

Set<String> _memorizedWordIds(Iterable<CardProgress> cards) => {
  for (final card in cards)
    if (card.state == LearningState.reviewing ||
        card.state == LearningState.mastered)
      card.key.wordId,
};

Iterable<CardKey> _missingKeys(
  String wordId,
  AppSettings settings,
  Map<CardKey, CardProgress> progress,
) {
  return enabledDirections(settings, wordId)
      .map((direction) => CardKey(wordId, direction))
      .where((key) => _isNew(progress[key]));
}

bool _isNew(CardProgress? card) =>
    card == null || card.state == LearningState.newWord;

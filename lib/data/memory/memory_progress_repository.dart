import 'package:rec_po_rec/data/memory/stable_sort.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/repository/progress_repository.dart';

/// [ProgressRepository] in memory, for tests; behaves like
/// `SqliteProgressRepository`:
///
/// - [save] of a card in the "new" state deletes it;
/// - [remove] deletes the cards and their log entries at or after
///   `logSince`, or all their log entries when it is `null`;
/// - [resetWords] keeps the log and the progress of form cards.
class MemoryProgressRepository implements ProgressRepository {
  new();

  final _cards = <CardKey, CardProgress>{};

  final _log = <AnswerLogEntry>[];

  @override
  Future<Map<CardKey, CardProgress>> allProgress() => Future.value({..._cards});

  @override
  Future<void> save(
    Iterable<CardProgress> cards, {
    Iterable<AnswerLogEntry> log = const [],
  }) {
    for (final card in cards) {
      if (card.state == LearningState.newWord) {
        _cards.remove(card.key);
      } else {
        _cards[card.key] = card;
      }
    }
    _log.addAll(log);

    return Future.value();
  }

  @override
  Future<void> remove(Iterable<CardKey> cards, {DateTime? logSince}) {
    final keys = cards.toSet();
    _cards.removeWhere((key, _) => keys.contains(key));
    _log.removeWhere(
      (entry) =>
          keys.contains(entry.card) &&
          (logSince == null || !entry.at.isBefore(logSince)),
    );

    return Future.value();
  }

  @override
  Future<void> resetWords(Iterable<String> wordIds) {
    final ids = wordIds.toSet();
    _cards.removeWhere((key, _) => !key.isForm && ids.contains(key.wordId));

    return Future.value();
  }

  @override
  Future<void> resetAll() {
    _cards.clear();

    return Future.value();
  }

  @override
  Future<List<AnswerLogEntry>> logSince(DateTime from) => Future.value(
    _log
        .where((entry) => !entry.at.isBefore(from))
        .sortedStably((left, right) => left.at.compareTo(right.at)),
  );
}

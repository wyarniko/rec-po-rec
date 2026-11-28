import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// Learning progress and the answer log, kept in the user's database.
///
/// Only cards that left the "new" state are stored; a missing card is new.
abstract interface class ProgressRepository {
  Future<Map<CardKey, CardProgress>> allProgress();

  /// Inserts or replaces the given cards and appends [log] in one
  /// transaction.
  Future<void> save(
    Iterable<CardProgress> cards, {
    Iterable<AnswerLogEntry> log = const [],
  });

  /// Removes the given cards and their log entries, for undo.
  Future<void> remove(Iterable<CardKey> cards, {DateTime? logSince});

  /// Forgets all progress of the given words ("сбросить прогресс").
  Future<void> resetWords(Iterable<String> wordIds);

  /// Log entries at or after [from], oldest first.
  Future<List<AnswerLogEntry>> logSince(DateTime from);
}

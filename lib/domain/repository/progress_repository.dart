import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// Learning progress and the answer log, kept in the user's database.
///
/// Only cards that left the "new" state are stored; a missing card is new.
/// Word cards and form cards ([CardKey.isForm]) are kept apart: resetting a
/// word leaves the progress of its forms (ADR 0004, decision 4).
abstract interface class ProgressRepository {
  /// Progress of word cards and form cards.
  Future<Map<CardKey, CardProgress>> allProgress();

  /// Inserts or replaces the given cards and appends [log] in one
  /// transaction.
  Future<void> save(
    Iterable<CardProgress> cards, {
    Iterable<AnswerLogEntry> log = const [],
  });

  /// Removes the given cards and their log entries, for undo.
  Future<void> remove(Iterable<CardKey> cards, {DateTime? logSince});

  /// Forgets the progress of the word cards of the given words («сбросить
  /// прогресс»); their form cards keep theirs.
  Future<void> resetWords(Iterable<String> wordIds);

  /// Forgets the progress of every card, form cards included («сбросить
  /// весь прогресс»). The log stays.
  Future<void> resetAll();

  /// Log entries at or after [from], oldest first.
  Future<List<AnswerLogEntry>> logSince(DateTime from);
}

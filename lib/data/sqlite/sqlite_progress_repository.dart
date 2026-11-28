import 'package:rec_po_rec/data/sqlite/sql_values.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/repository/progress_repository.dart';
import 'package:sqflite/sqflite.dart';

/// [ProgressRepository] over the `card_progress` and `answer_log` tables of
/// the user database.
///
/// - [save] of a card in the "new" state deletes its row: a missing card is
///   new.
/// - [remove] deletes the cards and their log entries at or after
///   `logSince`, or all their log entries when it is `null`.
/// - [resetWords] keeps the log: answers already given still count in the
///   statistics and the streak.
class SqliteProgressRepository implements ProgressRepository {
  const new(this._database);

  final Database _database;

  @override
  Future<Map<CardKey, CardProgress>> allProgress() async {
    final rows = await _database.query('card_progress');

    return {for (final card in rows.map(_progress)) card.key: card};
  }

  @override
  Future<void> save(
    Iterable<CardProgress> cards, {
    Iterable<AnswerLogEntry> log = const [],
  }) => _inBatch((batch) {
    for (final card in cards) {
      _putCard(batch, card);
    }
    for (final entry in log) {
      batch.insert('answer_log', _logRow(entry));
    }
  });

  @override
  Future<void> remove(Iterable<CardKey> cards, {DateTime? logSince}) =>
      _inBatch((batch) {
        for (final key in cards) {
          _deleteCard(batch, key);
          _deleteLog(batch, key, logSince);
        }
      });

  @override
  Future<void> resetWords(Iterable<String> wordIds) => _inBatch((batch) {
    for (final wordId in wordIds) {
      batch.delete('card_progress', where: 'word_id = ?', whereArgs: [wordId]);
    }
  });

  @override
  Future<List<AnswerLogEntry>> logSince(DateTime from) async {
    final rows = await _database.query(
      'answer_log',
      where: 'at_us >= ?',
      whereArgs: [SqlValues.time(from)],
      orderBy: 'at_us, id',
    );

    return [for (final row in rows) _logEntry(row)];
  }

  Future<void> _inBatch(void Function(Batch batch) fill) =>
      _database.transaction((txn) async {
        final batch = txn.batch();
        fill(batch);
        await batch.commit(noResult: true);
      });

  /// Stores [card], or deletes it when it is new: a missing card is new.
  static void _putCard(Batch batch, CardProgress card) {
    if (card.state == LearningState.newWord) {
      _deleteCard(batch, card.key);
    } else {
      batch.insert(
        'card_progress',
        _progressRow(card),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  static void _deleteCard(Batch batch, CardKey key) => batch.delete(
    'card_progress',
    where: 'word_id = ? AND direction = ?',
    whereArgs: [key.wordId, key.direction.name],
  );

  static void _deleteLog(Batch batch, CardKey key, DateTime? since) =>
      batch.delete(
        'answer_log',
        where: since == null
            ? 'word_id = ? AND direction = ?'
            : 'word_id = ? AND direction = ? AND at_us >= ?',
        whereArgs: [
          key.wordId,
          key.direction.name,
          if (since != null) SqlValues.time(since),
        ],
      );

  static CardKey _key(Map<String, Object?> row) => CardKey(
    row['word_id']! as String,
    Direction.values.byName(row['direction']! as String),
  );

  static Map<String, Object?> _progressRow(CardProgress card) => {
    'word_id': card.key.wordId,
    'direction': card.key.direction.name,
    'state': card.state.name,
    'review_number': card.reviewNumber,
    'ease': card.ease,
    'interval_us': SqlValues.duration(card.interval),
    'due_at_us': SqlValues.time(card.dueAt),
    'last_answered_at_us': SqlValues.time(card.lastAnsweredAt),
  };

  static CardProgress _progress(Map<String, Object?> row) => CardProgress(
    key: _key(row),
    state: LearningState.values.byName(row['state']! as String),
    reviewNumber: row['review_number']! as int,
    ease: (row['ease']! as num).toDouble(),
    interval: SqlValues.readDuration(row['interval_us']),
    dueAt: SqlValues.readTime(row['due_at_us']),
    lastAnsweredAt: SqlValues.readTime(row['last_answered_at_us']),
  );

  static Map<String, Object?> _logRow(AnswerLogEntry entry) => {
    'at_us': SqlValues.time(entry.at),
    'word_id': entry.card.wordId,
    'direction': entry.card.direction.name,
    'phase': entry.phase.name,
    'knew': SqlValues.flag(value: entry.knew),
    'interval_before_us': SqlValues.duration(entry.intervalBefore),
    'interval_after_us': SqlValues.duration(entry.intervalAfter),
    'state_before': entry.stateBefore?.name,
    'state_after': entry.stateAfter?.name,
  };

  static AnswerLogEntry _logEntry(Map<String, Object?> row) => AnswerLogEntry(
    at: SqlValues.readTime(row['at_us'])!,
    card: _key(row),
    phase: LearningPhase.values.byName(row['phase']! as String),
    knew: SqlValues.readFlag(row['knew']),
    intervalBefore: SqlValues.readDuration(row['interval_before_us']),
    intervalAfter: SqlValues.readDuration(row['interval_after_us']),
    stateBefore: SqlValues.readEnum(LearningState.values, row['state_before']),
    stateAfter: SqlValues.readEnum(LearningState.values, row['state_after']),
  );
}

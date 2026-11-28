import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// What one swipe changed; the caller saves it with
/// `ProgressRepository.save(result.progress, log: result.log)`.
@immutable
class AnswerResult {
  const new({this.progress = const [], this.log = const []});

  /// Cards whose progress changed, with their new progress.
  final List<CardProgress> progress;

  /// Log entries of the swipe, one per card it answered.
  final List<AnswerLogEntry> log;
}

import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Local day numbers ([localDayNumber]) with practice: at least one answer
/// in learning or review. Selection and «Пролистать» do not count, as for
/// the streak.
Set<int> practiceDays(Iterable<AnswerLogEntry> log) => {
  for (final entry in log)
    if (entry.phase != LearningPhase.selection) localDayNumber(entry.at),
};

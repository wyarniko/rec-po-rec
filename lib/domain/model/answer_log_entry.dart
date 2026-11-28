import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// One answer, written to the log. Statistics and the streak are built from
/// the log.
@immutable
class AnswerLogEntry {
  const new({
    required this.at,
    required this.card,
    required this.phase,
    required this.knew,
    this.intervalBefore,
    this.intervalAfter,
    this.stateBefore,
    this.stateAfter,
  });

  final DateTime at;

  final CardKey card;

  final LearningPhase phase;

  /// Swipe "знаю" (left) — `true`; "не знаю" (right) — `false`.
  final bool knew;

  final Duration? intervalBefore;

  final Duration? intervalAfter;

  final LearningState? stateBefore;

  final LearningState? stateAfter;

  /// A card moved from learning to review: counts toward the daily goal.
  bool get memorized =>
      stateBefore == LearningState.learning &&
      stateAfter == LearningState.reviewing;
}

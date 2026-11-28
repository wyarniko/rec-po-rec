import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Identifies a card: a word in one direction.
@immutable
class CardKey {
  const new(this.wordId, this.direction);

  final String wordId;

  final Direction direction;

  @override
  bool operator ==(Object other) =>
      other is CardKey &&
      other.wordId == wordId &&
      other.direction == direction;

  @override
  int get hashCode => Object.hash(wordId, direction);

  @override
  String toString() => 'CardKey($wordId, ${direction.name})';
}

/// Learning progress of one card. See `docs/product/learning.md`.
@immutable
class CardProgress {
  const new({
    required this.key,
    required this.state,
    this.reviewNumber = 0,
    this.ease = initialEase,
    this.interval,
    this.dueAt,
    this.lastAnsweredAt,
  });

  /// A card that was never selected.
  const new fresh(this.key)
    : state = LearningState.newWord,
      reviewNumber = 0,
      ease = initialEase,
      interval = null,
      dueAt = null,
      lastAnsweredAt = null;

  static const initialEase = 2.5;

  final CardKey key;

  final LearningState state;

  /// Number of the next review (1-based); 0 until the card is memorized.
  final int reviewNumber;

  /// Ease factor, 1.25–4.25.
  final double ease;

  /// Interval that led to [dueAt].
  final Duration? interval;

  /// When the card comes to review; `null` unless reviewing.
  final DateTime? dueAt;

  final DateTime? lastAnsweredAt;

  CardProgress copyWith({
    LearningState? state,
    int? reviewNumber,
    double? ease,
    Duration? interval,
    DateTime? dueAt,
    DateTime? lastAnsweredAt,
    bool clearSchedule = false,
  }) {
    return CardProgress(
      key: key,
      state: state ?? this.state,
      reviewNumber: reviewNumber ?? this.reviewNumber,
      ease: ease ?? this.ease,
      interval: clearSchedule ? null : interval ?? this.interval,
      dueAt: clearSchedule ? null : dueAt ?? this.dueAt,
      lastAnsweredAt: lastAnsweredAt ?? this.lastAnsweredAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CardProgress &&
      other.key == key &&
      other.state == state &&
      other.reviewNumber == reviewNumber &&
      other.ease == ease &&
      other.interval == interval &&
      other.dueAt == dueAt &&
      other.lastAnsweredAt == lastAnsweredAt;

  @override
  int get hashCode => Object.hash(
    key,
    state,
    reviewNumber,
    ease,
    interval,
    dueAt,
    lastAnsweredAt,
  );

  @override
  String toString() =>
      'CardProgress($key, ${state.name}, #$reviewNumber, ease $ease, due $dueAt)';
}

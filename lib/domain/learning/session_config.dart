import 'package:flutter/foundation.dart';

/// Sizes and gaps of a session (`docs/product/learning.md`, «Отбор» and
/// «Принято по умолчанию»).
@immutable
class SessionConfig {
  const new({
    this.portionSize = 5,
    this.showAgainAfter = 3,
    this.minCardsBetweenDirections = 5,
  });

  /// Words in a portion: what is left of the daily goal
  /// (`DailyProgress.portionSize`). A portion grows past it only to keep
  /// the verbs of an aspect pair together.
  final int portionSize;

  /// «Показать ещё»: the card comes back after this many other cards, or at
  /// the end when fewer are left.
  final int showAgainAfter;

  /// With both directions, at least this many other cards are shown
  /// between the two cards of one word, when possible.
  final int minCardsBetweenDirections;

  /// The same config with another [portionSize].
  SessionConfig withPortionSize(int size) => SessionConfig(
    portionSize: size,
    showAgainAfter: showAgainAfter,
    minCardsBetweenDirections: minCardsBetweenDirections,
  );
}

/// Side from which a card tests a word.
enum Direction {
  /// Serbian word shown, translation recalled ("узнавание").
  recognition,

  /// Translation shown, Serbian word recalled ("воспроизведение").
  production,
}

/// State of a card, and of a word derived from its cards.
///
/// Names follow `CONTEXT.md`: Новое, Знакомое, Заучивается, На повторении,
/// Освоено.
enum LearningState {
  /// Новое: not selected yet.
  newWord,

  /// Знакомое: dismissed on selection as already known.
  familiar,

  /// Заучивается: selected but not memorized yet.
  learning,

  /// На повторении: memorized, comes back after intervals.
  reviewing,

  /// Освоено: the interval reached the mastery threshold.
  mastered,
}

/// Phase a card is answered in.
enum LearningPhase {
  /// Отбор.
  selection,

  /// Заучивание.
  learning,

  /// Повторение.
  review,
}

/// What the «Новые слова» tab is doing.
enum NewWordsStage {
  /// Отбор: words of the next portion are being chosen.
  selection,

  /// Заучивание: cards of the chosen portion are being memorized.
  learning,

  /// «Новых слов нет»: no new words and nothing left to learn.
  empty,
}

/// What a session started from the home screen offers.
enum SessionMode {
  /// «Новые слова»: selection and learning only.
  newWords,

  /// «Повторение»: due cards only.
  review,

  /// Everything due for review first, then new words
  /// (`docs/product/learning.md`, «Принято по умолчанию», 3).
  mixed,
}

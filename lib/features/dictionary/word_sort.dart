/// Order of a word list.
enum WordSort {
  /// Most frequent first, as the dictionary keeps them.
  dictionary('По порядку словаря'),

  alphabet('По алфавиту'),

  /// Words on review, the nearest review first, grouped by day.
  nextReview('Сначала ближайшие');

  new(this.label);

  final String label;
}

import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Where the dictionary search looks.
enum SearchScope {
  /// Only the category the search was opened from.
  category(''),

  dictionary('Весь словарь'),

  /// Words the person has already met: in any state but new.
  started('Только начатые'),

  fresh('Только новые');

  new(this.label);

  final String label;

  /// «Еда» for a category, «Весь словарь» and so on.
  String labelFor(Category? category) =>
      this == SearchScope.category ? '«${category?.title}»' : label;

  /// Words to search; [category] is the one the search was opened from.
  Iterable<Word> wordsOf(AppStore store, Category? category) {
    final words = store.catalog.words;

    return switch (this) {
      SearchScope.dictionary => words,
      SearchScope.category => store.catalog.wordsIn(category?.id ?? ''),
      SearchScope.started => words.where((word) => !_isNew(store, word)),
      SearchScope.fresh => words.where((word) => _isNew(store, word)),
    };
  }

  static bool _isNew(AppStore store, Word word) =>
      store.stateOf(word.id) == LearningState.newWord;
}

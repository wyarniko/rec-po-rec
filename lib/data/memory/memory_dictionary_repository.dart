import 'package:rec_po_rec/data/memory/stable_sort.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/repository/dictionary_repository.dart';

/// [DictionaryRepository] over fixed lists, for tests. Orders categories
/// like the SQLite version: by `sortOrder`, ties in the given order.
class MemoryDictionaryRepository implements DictionaryRepository {
  new({
    List<Word> words = const [],
    List<Category> categories = const [],
    Map<String, List<FormSentence>> formSentences = const {},
  }) : _words = List.unmodifiable(words),
       _formSentences = Map.unmodifiable(formSentences),
       _categories = List.unmodifiable(
         categories.sortedStably(
           (left, right) => left.sortOrder.compareTo(right.sortOrder),
         ),
       );

  final List<Word> _words;

  final List<Category> _categories;

  final Map<String, List<FormSentence>> _formSentences;

  @override
  Future<List<Category>> categories() => Future.value(_categories);

  @override
  Future<List<Word>> words() => Future.value(_words);

  @override
  Future<Map<String, List<FormSentence>>> formSentences() =>
      Future.value(_formSentences);
}

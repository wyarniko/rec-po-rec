import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Read access to the shipped dictionary.
///
/// The dictionary is replaced as a whole when the app is updated; it never
/// holds user data. With at most a few thousand words the whole dictionary
/// is loaded into memory once, after the first frame.
abstract interface class DictionaryRepository {
  /// Built-in categories, ordered from simple to hard.
  Future<List<Category>> categories();

  /// All built-in words, including their category ids.
  Future<List<Word>> words();

  /// Sentences for the form drills by word id, in file order; words without
  /// any are absent.
  Future<Map<String, List<FormSentence>>> formSentences();
}

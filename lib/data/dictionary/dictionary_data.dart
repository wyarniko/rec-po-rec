import 'package:flutter/foundation.dart' show immutable;
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Contents of the shipped dictionary file `assets/dictionary/dictionary.json`.
@immutable
class DictionaryData {
  const new({
    required this.version,
    required this.categories,
    required this.words,
    this.sources = const {},
    this.formSentences = const {},
  });

  /// Raised with every dictionary update; a different version rebuilds the
  /// dictionary database.
  final int version;

  final List<Category> categories;

  final List<Word> words;

  /// Where each part of a word comes from, as word id → part → source, for
  /// example `{'voda': {'translation': 'ru.wiktionary'}}`.
  final Map<String, Map<String, String>> sources;

  /// Sentences for the form drills by word id; words without any are absent.
  final Map<String, List<FormSentence>> formSentences;
}

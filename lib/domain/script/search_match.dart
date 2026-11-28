import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// A word found by a search, with where the query matched it.
@immutable
class SearchMatch {
  const new({
    required this.word,
    required this.field,
    required this.rank,
    required this.range,
  });

  final Word word;

  /// The text of the word that matched.
  final SearchField field;

  final SearchRank rank;

  /// The matched part of [Word.serbian] (Latin script) or of
  /// [Word.translation], for highlighting.
  final MatchRange range;

  /// The matched part of the Cyrillic spelling of [Word.serbian], as
  /// [Transliterator.toCyrillic] gives it; `null` when the translation
  /// matched. A range that cuts `lj`, `nj` or `dž` takes the whole letter.
  MatchRange? get cyrillicRange {
    if (field != SearchField.serbian) return null;
    final latin = word.serbian;

    return (
      start: Transliterator.cyrillicIndex(latin, range.start + 1) - 1,
      end: Transliterator.cyrillicIndex(latin, range.end),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SearchMatch &&
      other.word == word &&
      other.field == field &&
      other.rank == rank &&
      other.range == range;

  @override
  int get hashCode => Object.hash(word, field, rank, range);

  @override
  String toString() =>
      'SearchMatch(${word.serbian}, ${field.name}, ${rank.name}, $range)';
}

/// Characters from `start` to `end`, exclusive.
typedef MatchRange = ({int start, int end});

/// A text of a word that search looks in.
enum SearchField {
  /// The Serbian text, in either script.
  serbian,

  translation,
}

/// How well a word matches a query; results are ordered by rank.
enum SearchRank {
  /// The query is the whole text or a whole meaning of the translation.
  exact,

  /// The query starts a word of the text.
  wordStart,

  /// The query is inside a word.
  contains,
}

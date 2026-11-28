import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/search_match.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Dictionary search. See `docs/product/dictionary.md#поиск`.
///
/// The query is looked for in the Serbian text, typed in either script, and
/// in the translation. Case does not matter, diacritics are optional
/// (`c` finds `č` and `ć`; `d` and `dj` find `đ`), `ё` is read as `е`.
/// Results go from an exact match to a match at the start of a word to a
/// match inside a word; then from frequent words to rare ones.
abstract final class SearchMatcher {
  /// Words that match [query], best first; none for an empty query.
  static List<Word> search(Iterable<Word> words, String query) => [
    for (final found in matches(words, query)) found.word,
  ];

  /// Like [search], with where each word matched.
  static List<SearchMatch> matches(Iterable<Word> words, String query) {
    final normalized = _Query.parse(query);
    if (normalized.isEmpty) return const [];
    final found = [for (final word in words) ?_match(word, normalized)];
    found.sort(_compare);

    return found;
  }

  /// Where [query] matches [word]; `null` when it does not.
  static SearchMatch? match(Word word, String query) {
    final normalized = _Query.parse(query);

    return normalized.isEmpty ? null : _match(word, normalized);
  }

  static SearchMatch? _match(Word word, _Query query) {
    final serbian = _find(_Folded.serbian(word.serbian), query.serbian);
    final translation = _find(_Folded.russian(word.translation), query.russian);
    final best = translation != null && _better(translation, serbian)
        ? (field: SearchField.translation, found: translation)
        : (field: SearchField.serbian, found: serbian);
    final found = best.found;

    return found == null
        ? null
        : SearchMatch(
            word: word,
            field: best.field,
            rank: found.rank,
            range: found.range,
          );
  }

  static bool _better(_Found candidate, _Found? other) =>
      other == null || candidate.rank.index < other.rank.index;

  /// The best occurrence of [query] in [text]; the first one among equals.
  static _Found? _find(_Folded text, String query) {
    if (query.isEmpty) return null;
    _Found? best;
    var index = text.text.indexOf(query);
    while (index >= 0) {
      final end = index + query.length;
      final found = (
        rank: _rankAt(text.text, index, end),
        range: text.original(index, end),
      );
      if (_better(found, best)) best = found;
      index = text.text.indexOf(query, index + 1);
    }

    return best;
  }

  static SearchRank _rankAt(String text, int start, int end) {
    if (_isWhole(text, start, end)) return SearchRank.exact;

    return start == 0 || !_isLetter(text[start - 1])
        ? SearchRank.wordStart
        : SearchRank.contains;
  }

  /// Whether [start]–[end] is the whole [text] or a whole comma-separated
  /// part of it.
  static bool _isWhole(String text, int start, int end) {
    final before = text.substring(0, start).trimRight();
    final after = text.substring(end).trimLeft();

    return (before.isEmpty || before.endsWith(',')) &&
        (after.isEmpty || after.startsWith(','));
  }

  static bool _isLetter(String char) =>
      char.toLowerCase() != char.toUpperCase();

  static int _compare(SearchMatch first, SearchMatch second) {
    final byRank = first.rank.index.compareTo(second.rank.index);
    if (byRank != 0) return byRank;
    final byFrequency = first.word.frequencyRank.compareTo(
      second.word.frequencyRank,
    );
    if (byFrequency != 0) return byFrequency;

    return first.word.serbian.compareTo(second.word.serbian);
  }
}

typedef _Found = ({SearchRank rank, MatchRange range});

/// The query in the two forms it is compared in.
class _Query {
  const new(this.serbian, this.russian);

  factory parse(String query) {
    final latin = Transliterator.toLatin(TextNormalizer.comparable(query));

    return _Query(_Folded.serbian(latin).text, TextNormalizer.russian(query));
  }

  /// Lower-case Latin without diacritics.
  final String serbian;

  /// Lower-case, `ё` read as `е`.
  final String russian;

  bool get isEmpty => serbian.isEmpty && russian.isEmpty;
}

/// Text brought to the form it is searched in, remembering where each
/// character came from.
class _Folded {
  const new(this.text, this._origin);

  /// Lower-case Latin without diacritics: `č` and `ć` become `c`, `š` `s`,
  /// `ž` `z`, and both `đ` and `dj` become `d`.
  factory serbian(String latin) => _Folded.fold(
    latin,
    letter: (lower) => _plain[lower] ?? lower,
    joinDj: true,
  );

  /// Lower-case, `ё` read as `е`.
  factory russian(String text) =>
      _Folded.fold(text, letter: (lower) => lower == 'ё' ? 'е' : lower);

  /// Lower-cases [text] character by character, replacing each character by
  /// [letter] of it; with [joinDj], `dj` counts as one character.
  factory fold(
    String text, {
    required String Function(String lower) letter,
    bool joinDj = false,
  }) {
    final out = StringBuffer();
    final origin = <int>[];
    var index = 0;
    while (index < text.length) {
      final folded = letter(text[index].toLowerCase());
      out.write(folded);
      origin.addAll(List.filled(folded.length, index));
      index += joinDj && _isDj(text, index) ? 2 : 1;
    }
    origin.add(text.length);

    return _Folded(out.toString(), origin);
  }

  static const _plain = {'č': 'c', 'ć': 'c', 'š': 's', 'ž': 'z', 'đ': 'd'};

  final String text;

  /// Index in the original text of each character of [text], and its length
  /// at the end.
  final List<int> _origin;

  /// The range in the original text that the range of [text] came from.
  MatchRange original(int start, int end) =>
      (start: _origin[start], end: _origin[end]);

  static bool _isDj(String latin, int index) =>
      latin[index].toLowerCase() == 'd' &&
      index + 1 < latin.length &&
      latin[index + 1].toLowerCase() == 'j';
}

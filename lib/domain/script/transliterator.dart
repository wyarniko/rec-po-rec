import 'package:rec_po_rec/domain/script/transliteration_exceptions.dart';

/// Converts Serbian text between Latin and Cyrillic script.
///
/// The dictionary stores Latin; Cyrillic is derived letter by letter
/// (`lj → љ`, `nj → њ`, `dž → џ`) with a list of exceptions where the pair
/// stands on a morpheme boundary (`injekcija → инјекција`), see
/// [TransliterationExceptions]. Cyrillic to Latin is unambiguous.
///
/// Characters that are not Serbian letters — spaces, punctuation, digits,
/// Russian-only letters such as `й` or `ь` — are kept as they are.
/// See `docs/product/dictionary.md#письмо`.
abstract final class Transliterator {
  static const _digraphs = {'lj': 'љ', 'nj': 'њ', 'dž': 'џ'};

  static const _letters = {
    'a': 'а', 'b': 'б', 'c': 'ц', 'č': 'ч', 'ć': 'ћ', 'd': 'д', 'đ': 'ђ', //
    'e': 'е', 'f': 'ф', 'g': 'г', 'h': 'х', 'i': 'и', 'j': 'ј', 'k': 'к', //
    'l': 'л', 'm': 'м', 'n': 'н', 'o': 'о', 'p': 'п', 'r': 'р', 's': 'с', //
    'š': 'ш', 't': 'т', 'u': 'у', 'v': 'в', 'z': 'з', 'ž': 'ж',
  };

  static const _cyrillicDigraphs = {'љ', 'њ', 'џ'};

  static final Map<String, String> _latinOf = {
    for (final entry in {..._letters, ..._digraphs}.entries)
      entry.value: entry.key,
  };

  /// Latin to Cyrillic, keeping case, spaces and punctuation.
  static String toCyrillic(
    String latin, {
    TransliterationExceptions exceptions = TransliterationExceptions.builtIn,
  }) => letters(latin, exceptions: exceptions).map(_cyrillicLetter).join();

  /// Cyrillic to Latin, keeping case, spaces and punctuation.
  ///
  /// An upper-case `Љ`, `Њ` or `Џ` becomes `LJ`, `NJ`, `DŽ` inside an
  /// all-caps word and `Lj`, `Nj`, `Dž` otherwise.
  static String toLatin(String cyrillic) {
    final out = StringBuffer();
    for (var i = 0; i < cyrillic.length; i++) {
      out.write(_latinLetter(cyrillic, i));
    }

    return out.toString();
  }

  /// Maps the index of a letter in [latin] to its index in
  /// [toCyrillic]`(latin)`, for highlighting the stressed vowel.
  ///
  /// An index inside `lj`, `nj` or `dž` maps past their Cyrillic letter.
  static int cyrillicIndex(
    String latin,
    int latinIndex, {
    TransliterationExceptions exceptions = TransliterationExceptions.builtIn,
  }) {
    var cyrillic = 0;
    var position = 0;
    for (final letter in letters(latin, exceptions: exceptions)) {
      if (position >= latinIndex) break;
      position += letter.length;
      cyrillic += 1;
    }

    return cyrillic;
  }

  /// Whether [text] contains a Cyrillic letter.
  static bool isCyrillic(String text) =>
      text.runes.any((rune) => rune >= 0x0400 && rune <= 0x04FF);

  /// Splits Latin text into the letters of the Serbian alphabet, keeping
  /// case: `lj`, `nj` and `dž` are one letter each unless an exception reads
  /// the pair as two letters. Every other character is a letter of its own.
  ///
  /// Each returned letter is one character of [toCyrillic]`(latin)`.
  static List<String> letters(
    String latin, {
    TransliterationExceptions exceptions = TransliterationExceptions.builtIn,
  }) {
    final result = <String>[];
    var index = 0;
    while (index < latin.length) {
      final next = _lettersAt(latin, index, exceptions);
      result.addAll(next);
      index += next.fold(0, (length, letter) => length + letter.length);
    }

    return result;
  }

  static List<String> _lettersAt(
    String latin,
    int index,
    TransliterationExceptions exceptions,
  ) {
    final stem = _isWordStart(latin, index)
        ? exceptions.stemAt(latin, index)
        : null;
    if (stem != null) return _splitStem(latin, index, stem.value);
    final pair = index + 1 < latin.length
        ? latin.substring(index, index + 2)
        : '';
    final length = _digraphs.containsKey(pair.toLowerCase()) ? 2 : 1;

    return [latin.substring(index, index + length)];
  }

  /// Cuts the Latin stem at [start] into letters as its Cyrillic spelling
  /// shows them.
  static List<String> _splitStem(String latin, int start, String cyrillic) {
    final result = <String>[];
    var index = start;
    for (final rune in cyrillic.runes) {
      final digraph = _cyrillicDigraphs.contains(String.fromCharCode(rune));
      final end = index + (digraph ? 2 : 1);
      result.add(latin.substring(index, end));
      index = end;
    }

    return result;
  }

  static String _cyrillicLetter(String latin) {
    final lower = latin.toLowerCase();
    final cyrillic = _digraphs[lower] ?? _letters[lower];

    return cyrillic == null ? latin : _withCase(cyrillic, latin);
  }

  static String _latinLetter(String text, int index) {
    final char = text[index];
    final latin = _latinOf[char.toLowerCase()];
    if (latin == null) return char;
    if (!_isUpper(char)) return latin;

    return _isAllCaps(text, index)
        ? latin.toUpperCase()
        : _withCase(latin, char);
  }

  /// Whether the upper-case letter at [index] belongs to an all-caps word.
  static bool _isAllCaps(String text, int index) {
    final next = index + 1 < text.length ? text[index + 1] : '';
    if (_isLetter(next)) return _isUpper(next);

    return index > 0 && _isUpper(text[index - 1]);
  }

  static bool _isWordStart(String text, int index) =>
      index == 0 || !_isLetter(text[index - 1]);

  static bool _isLetter(String char) =>
      char.toLowerCase() != char.toUpperCase();

  static bool _isUpper(String char) => char != char.toLowerCase();

  static String _withCase(String target, String source) {
    final upper = source.isNotEmpty && source[0] != source[0].toLowerCase();

    return upper ? target[0].toUpperCase() + target.substring(1) : target;
  }
}

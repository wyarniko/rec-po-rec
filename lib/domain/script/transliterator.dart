/// Converts Serbian text between Latin and Cyrillic script.
///
/// The dictionary stores Latin; Cyrillic is derived letter by letter
/// (`lj → љ`, `nj → њ`, `dž → џ`) with a list of exceptions where the pair
/// stands on a morpheme boundary (`injekcija → инјекција`).
/// See `docs/product/dictionary.md#письмо`.
///
/// Foundation version: the public API is fixed; the exception list and the
/// full test suite arrive with the script task.
abstract final class Transliterator {
  static const _digraphs = {'lj': 'љ', 'nj': 'њ', 'dž': 'џ'};

  static const _letters = {
    'a': 'а', 'b': 'б', 'c': 'ц', 'č': 'ч', 'ć': 'ћ', 'd': 'д', 'đ': 'ђ', //
    'e': 'е', 'f': 'ф', 'g': 'г', 'h': 'х', 'i': 'и', 'j': 'ј', 'k': 'к', //
    'l': 'л', 'm': 'м', 'n': 'н', 'o': 'о', 'p': 'п', 'r': 'р', 's': 'с', //
    'š': 'ш', 't': 'т', 'u': 'у', 'v': 'в', 'z': 'з', 'ž': 'ж',
  };

  /// Latin to Cyrillic, keeping case, spaces and punctuation.
  static String toCyrillic(String latin) {
    final out = StringBuffer();
    var i = 0;
    while (i < latin.length) {
      final pair = i + 1 < latin.length ? latin.substring(i, i + 2) : '';
      final digraph = _digraphs[pair.toLowerCase()];
      if (digraph != null) {
        out.write(_withCase(digraph, pair));
        i += 2;
        continue;
      }
      final char = latin[i];
      final letter = _letters[char.toLowerCase()];
      out.write(letter == null ? char : _withCase(letter, char));
      i += 1;
    }

    return out.toString();
  }

  /// Maps the index of a letter in [latin] to its index in
  /// [toCyrillic]`(latin)`, for highlighting the stressed vowel.
  static int cyrillicIndex(String latin, int latinIndex) {
    var cyrillic = 0;
    var i = 0;
    while (i < latinIndex) {
      final pair = i + 1 < latin.length ? latin.substring(i, i + 2) : '';
      i += _digraphs.containsKey(pair.toLowerCase()) ? 2 : 1;
      cyrillic += 1;
    }

    return cyrillic;
  }

  /// Whether [text] contains a Cyrillic letter.
  static bool isCyrillic(String text) =>
      text.runes.any((rune) => rune >= 0x0400 && rune <= 0x04FF);

  static String _withCase(String target, String source) {
    final upper = source.isNotEmpty && source[0] != source[0].toLowerCase();

    return upper ? target[0].toUpperCase() + target.substring(1) : target;
  }
}

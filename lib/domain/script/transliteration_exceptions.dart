/// Words where `lj`, `nj` or `dž` stand on the boundary between parts of the
/// word and are read as two letters (`injekcija → инјекција`, not
/// `ињекција`). See `docs/product/dictionary.md#письмо`.
///
/// An entry maps a lower-case Latin stem to its Cyrillic spelling. A stem
/// matches at the start of a word, ignoring case, so one entry covers the
/// dictionary form and all other forms that share the stem. Only the split of
/// the pair is taken from the Cyrillic spelling; case follows the Latin text.
class TransliterationExceptions {
  const new(this.entries);

  /// The exceptions known to the dictionary.
  static const builtIn = TransliterationExceptions({
    // `n` and `j` belong to different parts of the word.
    'injekcij': 'инјекциј',
  });

  /// No exceptions: every `lj`, `nj` and `dž` is one letter.
  static const none = TransliterationExceptions({});

  /// Lower-case Latin stem → its Cyrillic spelling.
  final Map<String, String> entries;

  /// The longest stem that [text] has at [index], ignoring case, as
  /// `latin → cyrillic`; `null` when none matches.
  MapEntry<String, String>? stemAt(String text, int index) {
    MapEntry<String, String>? longest;
    for (final entry in entries.entries) {
      final longer = entry.key.length > (longest?.key.length ?? 0);
      if (longer && _startsWith(text, index, entry.key)) {
        longest = entry;
      }
    }

    return longest;
  }

  static bool _startsWith(String text, int index, String stem) {
    final end = index + stem.length;

    return end <= text.length &&
        text.substring(index, end).toLowerCase() == stem;
  }
}

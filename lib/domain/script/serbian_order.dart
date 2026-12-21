import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Alphabetical order of Serbian words, by the Latin or the Cyrillic
/// alphabet.
///
/// Words are compared by their Cyrillic letters, where `lj`, `nj` and `dž`
/// are one letter each: the two alphabets differ only in the order of the
/// letters.
abstract final class SerbianOrder {
  /// a b c č ć d dž đ e f g h i j k l lj m n nj o p r s š t u v z ž
  static const _latin = 'абцчћдџђефгхијклљмнњопрсштувзж';

  static const _cyrillic = 'абвгдђежзијклљмнњопрстћуфхцчџш';

  /// The key to sort [latin] text by; compare keys with [compareKeys].
  static List<int> keyOf(String latin, {bool cyrillic = false}) {
    final letters = cyrillic ? _cyrillic : _latin;
    final text = Transliterator.toCyrillic(latin).toLowerCase();

    // Spaces and punctuation (-1) come before letters.
    return [
      for (var index = 0; index < text.length; index++)
        letters.indexOf(text[index]),
    ];
  }

  /// Compares two keys letter by letter; a shorter word comes first.
  static int compareKeys(List<int> first, List<int> second) {
    final shared = first.length < second.length ? first.length : second.length;
    for (var index = 0; index < shared; index++) {
      final order = first[index].compareTo(second[index]);
      if (order != 0) return order;
    }

    return first.length.compareTo(second.length);
  }
}

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// A letter of the Serbian alphabet with a hint how it sounds, for the
/// «Как читать» table. The Cyrillic form comes from [Transliterator].
@immutable
class SerbianLetter {
  const new(this.latin, this.sound);

  /// Letters a Russian speaker does not know, first in the table.
  static const notInRussian = [
    SerbianLetter('č', 'ч, твёрже русского'),
    SerbianLetter('ć', 'мягкое ч'),
    SerbianLetter('dž', 'дж слитно, твёрдо'),
    SerbianLetter('đ', 'мягкое дж'),
    SerbianLetter('j', 'й'),
    SerbianLetter('lj', 'ль'),
    SerbianLetter('nj', 'нь'),
    SerbianLetter('š', 'ш'),
    SerbianLetter('ž', 'ж'),
  ];

  /// Letters read as their Russian counterparts, in alphabet order.
  static const asInRussian = [
    SerbianLetter('a', 'а'),
    SerbianLetter('b', 'б'),
    SerbianLetter('c', 'ц'),
    SerbianLetter('d', 'д'),
    SerbianLetter('e', 'э'),
    SerbianLetter('f', 'ф'),
    SerbianLetter('g', 'г'),
    SerbianLetter('h', 'х'),
    SerbianLetter('i', 'и'),
    SerbianLetter('k', 'к'),
    SerbianLetter('l', 'л'),
    SerbianLetter('m', 'м'),
    SerbianLetter('n', 'н'),
    SerbianLetter('o', 'о'),
    SerbianLetter('p', 'п'),
    SerbianLetter('r', 'р'),
    SerbianLetter('s', 'с'),
    SerbianLetter('t', 'т'),
    SerbianLetter('u', 'у'),
    SerbianLetter('v', 'в'),
    SerbianLetter('z', 'з'),
  ];

  /// The letter in Latin script, lower case.
  final String latin;

  /// How it sounds, in Russian.
  final String sound;

  String get cyrillic => Transliterator.toCyrillic(latin);
}

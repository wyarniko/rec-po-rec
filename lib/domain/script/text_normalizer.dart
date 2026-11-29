import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Brings typed or imported text to a form in which it can be compared.
abstract final class TextNormalizer {
  static final _whitespace = RegExp(r'\s+');

  static final _punctuation = RegExp('''[.,!?;:…"'«»„“”‘’‚]''');

  static final _decomposed = RegExp('[cszCSZ][\u030C\u0301]');

  static const _composed = {
    'c\u030C': 'č', 'c\u0301': 'ć', 's\u030C': 'š', 'z\u030C': 'ž', //
    'C\u030C': 'Č', 'C\u0301': 'Ć', 'S\u030C': 'Š', 'Z\u030C': 'Ž',
  };

  /// Trims [text] and collapses each run of whitespace inside it into one
  /// space.
  static String squeeze(String text) =>
      text.trim().replaceAll(_whitespace, ' ');

  /// [squeeze]d and lower-case: compares text regardless of case and spacing.
  static String comparable(String text) => squeeze(text).toLowerCase();

  /// [text] without punctuation (`. , ! ? ; : …` and quotes), each mark read
  /// as a space, [squeeze]d: `Hvala lepo!` → `Hvala lepo`.
  static String withoutPunctuation(String text) =>
      squeeze(text.replaceAll(_punctuation, ' '));

  /// Serbian text in either script as lower-case Latin with squeezed spaces.
  /// Diacritics are kept: two texts with the same key are the same word.
  static String serbianKey(String text) =>
      Transliterator.toLatin(comparable(composeDiacritics(text)));

  /// Russian text compared regardless of case and spacing, `ё` read as `е`.
  static String russian(String text) => comparable(text).replaceAll('ё', 'е');

  /// The meanings of a translation: its comma-separated parts, [squeeze]d,
  /// without empty ones.
  static List<String> meanings(String translation) => [
    for (final part in translation.split(','))
      if (squeeze(part).isNotEmpty) squeeze(part),
  ];

  /// Replaces a Latin letter followed by a combining caron or acute accent
  /// with the precomposed Serbian letter (`c` + `ˇ` → `č`), as some editors
  /// save files in decomposed form.
  static String composeDiacritics(String text) => text.replaceAllMapped(
    _decomposed,
    (match) => _composed[match[0]] ?? match[0]!,
  );
}

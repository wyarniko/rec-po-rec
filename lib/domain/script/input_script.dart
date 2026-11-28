/// Script in which a person types an answer; switches the row of special
/// letters above the keyboard. See `docs/product/dictionary.md#ввод-ответа`.
enum InputScript {
  latin,
  cyrillic,

  /// No letter typed yet, or the first letter is of neither script.
  unknown,
}

/// Special Latin letters shown above the keyboard.
const latinSpecialLetters = ['š', 'đ', 'č', 'ć', 'ž'];

/// Special Cyrillic letters shown above the keyboard.
const cyrillicSpecialLetters = ['ј', 'љ', 'њ', 'ђ', 'ћ', 'џ'];

/// The script of the first letter in [text]; spaces, digits and punctuation
/// are skipped. A letter of neither script gives [InputScript.unknown].
InputScript detectInputScript(String text) {
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    if (char.toLowerCase() != char.toUpperCase()) return _scriptOf(rune);
  }

  return InputScript.unknown;
}

InputScript _scriptOf(int rune) {
  if (rune >= 0x0400 && rune <= 0x04FF) return InputScript.cyrillic;

  // Basic Latin and the Latin-1 Supplement and Extended-A/B blocks.
  return rune <= 0x024F ? InputScript.latin : InputScript.unknown;
}

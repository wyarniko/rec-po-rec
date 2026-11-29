/// Serbian Cyrillic text spelled for a Russian voice: the letters Russian
/// has not got are replaced with the closest Russian ones. The result is
/// approximate and used only when no engine has a Serbian voice.
abstract final class RussianVoiceText {
  static const _replacements = {
    'ј': 'й', 'Ј': 'Й', 'љ': 'ль', 'Љ': 'Ль', 'њ': 'нь', 'Њ': 'Нь', //
    'ћ': 'ч', 'Ћ': 'Ч', 'ђ': 'дж', 'Ђ': 'Дж', 'џ': 'дж', 'Џ': 'Дж',
  };

  /// [cyrillic] with `ј → й`, `љ → ль`, `њ → нь`, `ћ → ч`, `ђ → дж`,
  /// `џ → дж`; everything else is kept.
  static String fromCyrillic(String cyrillic) => cyrillic
      .split('')
      .map((letter) => _replacements[letter] ?? letter)
      .join();
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Row of 44×44 keys above the keyboard for Serbian letters missing from it.
///
/// The screen picks the set by the script the person started typing in
/// (see `docs/product/dictionary.md#ввод-ответа`).
class SpecialLettersBar extends StatelessWidget {
  const new({required this.onLetter, this.letters = latin, super.key});

  /// Latin letters with diacritics.
  static const latin = ['š', 'đ', 'č', 'ć', 'ž'];

  /// Cyrillic letters missing from the Russian keyboard.
  static const cyrillic = ['ј', 'љ', 'њ', 'ђ', 'ћ', 'џ'];

  static const double keySize = 44;

  final List<String> letters;

  /// Inserts the tapped letter.
  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        for (final letter in letters)
          _LetterKey(letter: letter, onLetter: onLetter),
      ],
    );
  }
}

class _LetterKey extends StatelessWidget {
  const new({required this.letter, required this.onLetter});

  static const _radius = BorderRadius.all(Radius.circular(10));

  final String letter;

  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox.square(
      dimension: SpecialLettersBar.keySize,
      child: Material(
        color: AppPalette.of(context).surface2,
        borderRadius: _radius,
        child: InkWell(
          onTap: () => onLetter(letter),
          borderRadius: _radius,
          child: Center(
            child: Text(
              letter,
              style: theme.textTheme.titleMedium?.copyWith(
                fontFamily: AppTheme.serbianFontFamily,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

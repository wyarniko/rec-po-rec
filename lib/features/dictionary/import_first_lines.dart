import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/import/import_preview.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';

/// The first words of an import file as they were read, in the order of
/// the file: the Serbian word, the translation and «уже есть» for a word
/// the dictionary already has (UX audit, D7).
class ImportFirstLines extends StatelessWidget {
  const new({required this.preview, super.key});

  /// Words shown.
  static const count = 5;

  final ImportPreview preview;

  @override
  Widget build(BuildContext context) {
    final existing = preview.existingWords.toSet();
    final words = [...preview.newWords, ...preview.existingWords]
      ..sort((a, b) => a.line.compareTo(b.line));
    if (words.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        const SectionLabel(
          'Первые строки',
          padding: EdgeInsetsDirectional.only(start: 4, top: 8),
        ),
        RoundedPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              for (final word in words.take(count))
                _Line(word: word, existing: existing.contains(word)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const new({required this.word, required this.existing});

  final ImportedWord word;

  final bool existing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        spacing: 8,
        children: [
          Expanded(child: _WordText(word: word)),
          if (existing) const MutedText('уже есть'),
        ],
      ),
    );
  }
}

/// «slovo — буква»: the word in Lora, the translation in the interface
/// font.
class _WordText extends StatelessWidget {
  const new({required this.word});

  static const _translationStyle = TextStyle(
    fontFamily: AppTheme.uiFontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
  );

  final ImportedWord word;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: word.serbian,
        style: TextStyle(
          fontFamily: AppTheme.serbianFontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        children: [
          TextSpan(text: ' — ${word.translation}', style: _translationStyle),
        ],
      ),
    );
  }
}

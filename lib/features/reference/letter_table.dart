import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/reference/serbian_letter.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Rows of letters: Latin, Cyrillic, the sound in Russian and a speak
/// button, which is hidden without a Serbian voice.
class LetterTable extends StatelessWidget {
  const new({required this.letters, this.showHeader = false, super.key});

  /// Widths of the Latin and the Cyrillic columns.
  static const latinWidth = 56.0;
  static const cyrillicWidth = 52.0;

  final List<SerbianLetter> letters;

  /// Shows the column titles «LAT», «КИР», «ЗВУК».
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showHeader) const _HeaderRow(),
          for (final (index, letter) in letters.indexed) ...[
            if (index > 0 || showHeader) const Divider(),
            _LetterRow(letter),
          ],
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ExcludeSemantics(
      child: SizedBox(
        height: 36,
        child: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Row(
            children: [
              SizedBox(
                width: LetterTable.latinWidth,
                child: Text('LAT', style: style),
              ),
              SizedBox(
                width: LetterTable.cyrillicWidth,
                child: Text('КИР', style: style),
              ),
              Text('ЗВУК', style: style),
            ],
          ),
        ),
      ),
    );
  }
}

class _LetterRow extends StatelessWidget {
  const new(this.letter);

  final SerbianLetter letter;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 4),
          child: Row(
            children: [
              _Glyph(letter.latin, width: LetterTable.latinWidth),
              _Glyph(
                letter.cyrillic,
                width: LetterTable.cyrillicWidth,
                secondary: true,
              ),
              Expanded(
                child: Text(
                  letter.sound,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
              _SpeakLetter(letter),
            ],
          ),
        ),
      ),
    );
  }
}

/// Speaks the letter; hidden without a Serbian voice.
class _SpeakLetter extends StatelessWidget {
  const new(this.letter);

  final SerbianLetter letter;

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);

    return SpeechButton(
      text: letter.latin,
      onPressed: speech.isAvailable ? () => _speak(context, speech) : null,
      tooltip: 'Озвучить ${letter.latin}',
    );
  }

  void _speak(BuildContext context, SpeechService speech) {
    final settings = AppStoreScope.read(context).settings;
    unawaited(
      speech.speak(
        letter.latin,
        rate: settings.speechRate,
        voiceName: settings.voiceName,
      ),
    );
  }
}

/// A letter in the serif font of Serbian words: Latin bold, Cyrillic in
/// the secondary color.
class _Glyph extends StatelessWidget {
  const new(this.text, {required this.width, this.secondary = false});

  final String text;

  final double width;

  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: width,
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.serbianFontFamily,
          fontSize: 24,
          fontWeight: secondary ? FontWeight.w400 : FontWeight.w600,
          color: secondary ? scheme.onSurfaceVariant : scheme.onSurface,
        ),
      ),
    );
  }
}

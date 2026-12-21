import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Serbian word in the chosen script, with the stressed vowel marked.
///
/// [ScriptMode.both] shows Latin large and Cyrillic one line below, or
/// after it with [inline];
/// [ScriptMode.latinOnly] and [ScriptMode.cyrillicOnly] show one line. The
/// stressed vowel takes the `primary` color and an underline.
class SerbianWordText extends StatelessWidget {
  const new(
    this.latin, {
    this.script = ScriptMode.both,
    this.stressIndex,
    this.showStress = true,
    this.size = SerbianTextSize.display,
    this.textAlign = TextAlign.center,
    this.inline = false,
    super.key,
  });

  /// The word as stored: Latin script.
  final String latin;

  final ScriptMode script;

  /// Index in [latin] of the stressed vowel; `null` when unknown.
  final int? stressIndex;

  /// The "показывать ударение" setting.
  final bool showStress;

  final SerbianTextSize size;

  final TextAlign textAlign;

  /// Cyrillic follows Latin on the same line: a dense list.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final main = _style(size.mainSize, FontWeight.w600, scheme.onSurface);
    final stress = showStress ? stressIndex : null;
    final cyrillic = Transliterator.toCyrillic(latin);
    final cyrillicStress = _inCyrillic(stress);

    return switch (script) {
      ScriptMode.latinOnly => _StressedText(latin, main, stress, textAlign),
      ScriptMode.cyrillicOnly => _StressedText(
        cyrillic,
        main,
        cyrillicStress,
        textAlign,
      ),
      ScriptMode.both => _BothScripts(
        inline: inline,
        centered: textAlign == TextAlign.center,
        top: _StressedText(latin, main, stress, textAlign),
        bottom: _StressedText(
          cyrillic,
          _style(size.secondarySize, FontWeight.w400, scheme.onSurfaceVariant),
          cyrillicStress,
          textAlign,
        ),
      ),
    };
  }

  /// Index of the stressed letter in the Cyrillic form of [latin].
  int? _inCyrillic(int? stress) =>
      stress == null ? null : Transliterator.cyrillicIndex(latin, stress);

  TextStyle _style(double fontSize, FontWeight weight, Color color) =>
      TextStyle(
        fontFamily: AppTheme.serbianFontFamily,
        fontSize: fontSize,
        fontWeight: weight,
        height: 1.2,
        color: color,
      );
}

/// Size of [SerbianWordText]: font sizes of the main line and of the
/// Cyrillic line under it.
enum SerbianTextSize {
  /// The word on a card.
  display(46, 21),

  /// Headers and lists with large words.
  title(28, 17),

  /// Words in a list or a line of text.
  body(18, 15);

  new(this.mainSize, this.secondarySize);

  final double mainSize;

  final double secondarySize;
}

/// Latin over Cyrillic, or side by side with [inline].
class _BothScripts extends StatelessWidget {
  const new({
    required this.inline,
    required this.centered,
    required this.top,
    required this.bottom,
  });

  final bool inline;

  final bool centered;

  final Widget top;

  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    if (inline) {
      return Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [top, bottom],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [top, bottom],
    );
  }
}

class _StressedText extends StatelessWidget {
  const new(this.text, this.style, this.stress, this.textAlign);

  final String text;

  final TextStyle style;

  /// Index of the stressed letter in [text].
  final int? stress;

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final index = stress;
    if (index == null || index < 0 || index >= text.length) {
      return Text(text, style: style, textAlign: textAlign);
    }
    final accent = Theme.of(context).colorScheme.primary;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text[index],
            style: TextStyle(
              color: accent,
              decoration: TextDecoration.underline,
              decorationColor: accent,
              decorationThickness: 2,
            ),
          ),
          TextSpan(text: text.substring(index + 1)),
        ],
      ),
      style: style,
      textAlign: textAlign,
    );
  }
}

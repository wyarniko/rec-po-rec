import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/features/session/script_text.dart';

/// The Serbian sentence of a form card in the chosen [script] (Cyrillic for
/// [ScriptMode.cyrillicOnly], Latin otherwise, like examples): with a gap in
/// place of the form on the closed card, with the form highlighted on the
/// open one. It wraps like any text, so the gap stays in view on a narrow
/// screen.
class FormSentenceText extends StatelessWidget {
  const new({
    required this.sentence,
    required this.script,
    this.gap = false,
    super.key,
  });

  /// What the gap looks like.
  static const gapText = '_____';

  /// What a screen reader says for the gap.
  static const gapLabel = 'пропуск';

  final FormSentence sentence;

  final ScriptMode script;

  /// The form is hidden behind a gap.
  final bool gap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = TextStyle(
      fontFamily: AppTheme.serbianFontFamily,
      fontSize: 24,
      height: 1.35,
      color: scheme.onSurface,
    );
    final parts = sentence.gap;
    if (parts == null) {
      return Text(
        inScript(sentence.serbian, script),
        textAlign: TextAlign.center,
        style: style,
      );
    }
    final marked = TextStyle(
      color: scheme.primary,
      fontWeight: FontWeight.w700,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: inScript(parts.before, script)),
          if (gap)
            TextSpan(text: gapText, style: marked, semanticsLabel: gapLabel)
          else
            TextSpan(text: inScript(parts.form, script), style: marked),
          TextSpan(text: inScript(parts.after, script)),
        ],
      ),
      textAlign: TextAlign.center,
      style: style,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/script_text.dart';

/// The word whose form fills the gap: «Слово: biti — быть».
class FormHintLine extends StatelessWidget {
  const new({
    required this.word,
    required this.script,
    this.textAlign = TextAlign.center,
    super.key,
  });

  final Word word;

  final ScriptMode script;

  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Text.rich(
      TextSpan(
        text: 'Слово: ',
        children: [
          TextSpan(
            text: inScript(word.serbian, script),
            style: TextStyle(
              fontFamily: AppTheme.serbianFontFamily,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          TextSpan(text: ' — ${word.translation}'),
        ],
      ),
      textAlign: textAlign,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

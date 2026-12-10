import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/session/script_text.dart';

/// «Варианты»: four options as pills; any choice opens the card.
class ChoiceList extends StatelessWidget {
  const new({
    required this.options,
    required this.target,
    required this.script,
    required this.onChosen,
    super.key,
  });

  final List<Word> options;

  /// What an option shows: the Serbian word or the translation.
  final AnswerTarget target;

  final ScriptMode script;

  final ValueChanged<Word> onChosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final option in options)
          _Option(
            key: ValueKey(option.id),
            onPressed: () => onChosen(option),
            child: target == AnswerTarget.serbian
                ? _SerbianOption(latin: option.serbian, script: script)
                : Text(
                    option.translation,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        const _ChoiceNote(),
      ],
    );
  }
}

/// «Варианты» of a form card (ADR 0004): forms of the word as pills.
class FormChoiceList extends StatelessWidget {
  const new({
    required this.forms,
    required this.script,
    required this.onChosen,
    super.key,
  });

  /// Forms in lower case, in Latin script.
  final List<String> forms;

  final ScriptMode script;

  final ValueChanged<String> onChosen;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final form in forms)
          _Option(
            key: ValueKey(form),
            onPressed: () => onChosen(form),
            child: _SerbianOption(latin: form, script: script),
          ),
        const _ChoiceNote(),
      ],
    );
  }
}

class _ChoiceNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      'Любой выбор откроет карточку',
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const new({required this.onPressed, required this.child, super.key});

  static final _style = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 60)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 24, vertical: 12),
    ),
    alignment: Alignment.centerLeft,
    // A fixed radius, half the minimum height: a one-line option is a pill,
    // a phrase that wraps stays a rounded rectangle instead of an ellipse.
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
    ),
  );

  final VoidCallback onPressed;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(onPressed: onPressed, style: _style, child: child);
  }
}

/// The word in the main script, with Cyrillic on the right for
/// [ScriptMode.both]. Both sides wrap, so a long phrase never squeezes the
/// main script into a column of syllables.
class _SerbianOption extends StatelessWidget {
  const new({required this.latin, required this.script});

  final String latin;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            inScript(latin, script),
            style: TextStyle(
              fontFamily: AppTheme.serbianFontFamily,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
        if (script == ScriptMode.both)
          Flexible(
            child: Text(
              Transliterator.toCyrillic(latin),
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: AppTheme.serbianFontFamily,
                fontSize: 14,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

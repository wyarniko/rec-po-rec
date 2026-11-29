import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/special_letters_bar.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/duplicate_warning.dart';
import 'package:rec_po_rec/features/dictionary/field_decoration.dart';
import 'package:rec_po_rec/features/dictionary/word_draft.dart';

/// The Serbian word of an own word, in either script. Under the field: the
/// word in the other script, the special letters and the warning when the
/// word is already in the dictionary.
class SerbianWordField extends StatelessWidget {
  const new({
    required this.controller,
    this.exceptWordId,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;

  /// The word being edited: it does not count as a duplicate of itself.
  final String? exceptWordId;

  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _SerbianInput(controller: controller, autofocus: autofocus),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) => _Help(
            text: controller.text,
            exceptWordId: exceptWordId,
            onLetter: _insert,
          ),
        ),
      ],
    );
  }

  /// Puts [letter] in place of the selection, or at the end.
  void _insert(String letter) {
    final value = controller.value;
    final range = value.selection.isValid
        ? value.selection
        : TextRange.collapsed(value.text.length);
    controller.value = value.replaced(range, letter);
  }
}

class _SerbianInput extends StatelessWidget {
  const new({required this.controller, required this.autofocus});

  final TextEditingController controller;

  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.next,
      style: TextStyle(
        fontFamily: AppTheme.serbianFontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),
      // The hint is interface text, not a typed word (UX audit, D6).
      decoration: FieldDecoration.of(
        context,
        label: 'Сербское слово',
        hint: 'Латиницей или кириллицей',
      ).copyWith(hintStyle: hintStyle(scheme)),
      validator: WordDraft.serbianError,
    );
  }

  /// Onest 400 in `onSurfaceVariant`.
  static TextStyle hintStyle(ColorScheme scheme) => TextStyle(
    fontFamily: AppTheme.uiFontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: scheme.onSurfaceVariant,
  );
}

class _Help extends StatelessWidget {
  const new({
    required this.text,
    required this.exceptWordId,
    required this.onLetter,
  });

  final String text;

  final String? exceptWordId;

  final ValueChanged<String> onLetter;

  @override
  Widget build(BuildContext context) {
    final latin = WordDraft.toLatin(text);
    final duplicate = AppStoreScope.of(context)
        .wordsWithSerbian(latin, exceptWordId: exceptWordId)
        .firstOrNull;
    final cyrillic = detectInputScript(text) == InputScript.cyrillic;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (latin.isNotEmpty)
          _OtherScript(latin: latin, typedCyrillic: cyrillic),
        SpecialLettersBar(
          letters: cyrillic
              ? SpecialLettersBar.cyrillic
              : SpecialLettersBar.latin,
          onLetter: onLetter,
        ),
        if (duplicate != null) DuplicateWarning(word: duplicate),
      ],
    );
  }
}

/// «Кириллица сама: инјекција», or the Latin spelling of a word typed in
/// Cyrillic.
class _OtherScript extends StatelessWidget {
  const new({required this.latin, required this.typedCyrillic});

  final String latin;

  final bool typedCyrillic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text.rich(
        TextSpan(
          text: typedCyrillic ? 'Латиница сама: ' : 'Кириллица сама: ',
          children: [
            TextSpan(
              text: typedCyrillic ? latin : Transliterator.toCyrillic(latin),
              style: TextStyle(
                fontFamily: AppTheme.serbianFontFamily,
                fontSize: 17,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
        style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
      ),
    );
  }
}

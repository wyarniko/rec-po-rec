import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/example_controllers.dart';
import 'package:rec_po_rec/features/dictionary/field_decoration.dart';
import 'package:rec_po_rec/features/dictionary/word_draft.dart';

/// The two fields of an example in the word editor: the Serbian sentence
/// and its translation. Both are optional, but one needs the other.
class ExampleFields extends StatelessWidget {
  const new({required this.controllers, this.onRemove, super.key});

  /// Up to three examples per word.
  static const maxCount = 3;

  final ExampleControllers controllers;

  /// Removes the example; `null` hides the button.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _SentenceField(controllers: controllers, onRemove: onRemove),
        TextFormField(
          controller: controllers.russian,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.sentences,
          decoration: FieldDecoration.of(
            context,
            label: 'Перевод примера',
            hint: 'По-русски',
          ),
          validator: (text) =>
              WordDraft.exampleTranslationError(text, controllers.serbian.text),
        ),
      ],
    );
  }
}

class _SentenceField extends StatelessWidget {
  const new({required this.controllers, required this.onRemove});

  final ExampleControllers controllers;

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;

    return TextFormField(
      controller: controllers.serbian,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(
        fontFamily: AppTheme.serbianFontFamily,
        fontSize: 16,
      ),
      decoration: FieldDecoration.of(
        context,
        label: 'Пример (необязательно)',
        hint: 'Предложение по-сербски',
        suffixIcon: remove == null
            ? null
            : IconButton(
                onPressed: remove,
                icon: const Icon(Icons.close),
                tooltip: 'Убрать пример',
              ),
      ),
      validator: (text) =>
          WordDraft.exampleError(text, controllers.russian.text),
    );
  }
}

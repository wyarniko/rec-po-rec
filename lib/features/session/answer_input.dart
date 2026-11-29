import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// «Написать»: the answer field, what it takes and the attempt
/// («Латиницей или кириллицей · Попытка 1 из 3»), «Подсказка» for the next
/// letter and «Проверить» (`docs/product/learning.md`, «Заучивание»). The
/// keyboard «готово» checks the answer too and keeps the keyboard open for
/// the next attempt.
class AnswerInput extends StatelessWidget {
  const new({
    required this.controller,
    required this.target,
    required this.wrongAttempts,
    required this.onSubmit,
    required this.onHint,
    super.key,
  });

  final TextEditingController controller;

  final AnswerTarget target;

  /// Wrong attempts so far: the field shows the error after the first.
  final int wrongAttempts;

  final ValueChanged<String> onSubmit;

  /// «Подсказка»: puts the next letter of the answer.
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    // Taps on the buttons belong to the field: the keyboard stays up.
    return TextFieldTapRegion(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _Field(owner: this),
          _Attempts(
            serbian: target == AnswerTarget.serbian,
            attempt: wrongAttempts + 1,
          ),
          _Actions(onHint: onHint, onCheck: () => onSubmit(controller.text)),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const new({required this.owner});

  static const _radius = BorderRadius.all(Radius.circular(16));

  final AnswerInput owner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final serbian = owner.target == AnswerTarget.serbian;

    return TextField(
      controller: owner.controller,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.done,
      onEditingComplete: () => owner.onSubmit(owner.controller.text),
      style: serbian
          ? TextStyle(
              fontFamily: AppTheme.serbianFontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface,
            )
          : theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: serbian ? 'Сербское слово' : 'Перевод',
        errorText: owner.wrongAttempts > 0
            ? 'Неверно — попробуйте ещё раз'
            : null,
        border: const OutlineInputBorder(borderRadius: _radius),
      ),
    );
  }
}

/// What the field takes and «Попытка N из 3».
class _Attempts extends StatelessWidget {
  const new({required this.serbian, required this.attempt});

  final bool serbian;

  final int attempt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      fontSize: 13,
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Text(
            serbian ? 'Латиницей или кириллицей' : 'По-русски',
            style: style,
          ),
        ),
        Text('Попытка $attempt из ${CardAnswer.maxAttempts}', style: style),
      ],
    );
  }
}

/// «Подсказка» and «Проверить».
class _Actions extends StatelessWidget {
  const new({required this.onHint, required this.onCheck});

  final VoidCallback onHint;

  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 8,
      children: [
        Flexible(
          child: Tooltip(
            message: 'Подставить следующую букву',
            child: TextButton.icon(
              onPressed: onHint,
              icon: const Icon(Icons.lightbulb_outline),
              label: const _OneLine('Подсказка'),
            ),
          ),
        ),
        Flexible(
          child: FilledButton(
            onPressed: onCheck,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            child: const _OneLine('Проверить'),
          ),
        ),
      ],
    );
  }
}

/// A button label that never wraps: it shrinks with an ellipsis when large
/// text leaves no room.
class _OneLine extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
  }
}

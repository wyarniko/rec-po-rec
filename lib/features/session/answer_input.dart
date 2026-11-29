import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// «Ввести»: the answer field with «?» for the next letter and the attempt
/// count (`docs/product/learning.md`, «Заучивание»). The keyboard «готово»
/// checks the answer and keeps the keyboard open for the next attempt.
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

  /// «?»: puts the next letter of the answer.
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(child: _Field(owner: this)),
            _HintButton(onPressed: onHint),
          ],
        ),
        _Attempts(attempt: wrongAttempts + 1),
      ],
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

class _HintButton extends StatelessWidget {
  const new({required this.onPressed});

  static const _style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(56)),
    fixedSize: WidgetStatePropertyAll(Size.square(56)),
    padding: WidgetStatePropertyAll(EdgeInsets.zero),
    shape: WidgetStatePropertyAll(CircleBorder()),
    textStyle: WidgetStatePropertyAll(
      TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    ),
  );

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Подставить следующую букву',
      child: FilledButton.tonal(
        onPressed: onPressed,
        style: _style,
        child: const Text('?'),
      ),
    );
  }
}

/// Dots of the attempts with «Попытка N из 3».
class _Attempts extends StatelessWidget {
  const new({required this.attempt});

  final int attempt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      spacing: 8,
      children: [
        for (var index = 0; index < CardAnswer.maxAttempts; index++)
          _Dot(filled: index < attempt),
        Expanded(
          child: Text(
            'Попытка $attempt из ${CardAnswer.maxAttempts}',
            style: style,
          ),
        ),
        Text('Ввод — проверить', style: style),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? scheme.primary : null,
          border: filled
              ? null
              : Border.all(color: scheme.onSurfaceVariant, width: 1.5),
        ),
      ),
    );
  }
}

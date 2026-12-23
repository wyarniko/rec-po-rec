import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// «Писать ответ»: the answer field, «Подсказка» for the next letter and
/// «Проверить», which is «Показать» while the field is empty
/// (`docs/product/learning.md`, «Заучивание»). The attempts are counted from
/// the first mistake. The keyboard «готово» checks the answer too and keeps
/// the keyboard open for the next attempt.
class AnswerInput extends StatelessWidget {
  const new({
    required this.controller,
    required this.target,
    required this.wrongAttempts,
    required this.onSubmit,
    required this.onHint,
    required this.onReveal,
    super.key,
  });

  final TextEditingController controller;

  final AnswerTarget target;

  /// Wrong attempts so far: the field shows the error after the first.
  final int wrongAttempts;

  final ValueChanged<String> onSubmit;

  /// «Подсказка»: puts the next letter of the answer.
  final VoidCallback onHint;

  /// «Показать»: the person gives up.
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    // Taps on the buttons belong to the field: the keyboard stays up.
    return TextFieldTapRegion(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _Field(owner: this),
          _Actions(owner: this),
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
    final wrong = owner.wrongAttempts;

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
        hintText: serbian ? 'Сербское слово' : 'Перевод',
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        errorText: wrong > 0
            ? 'Неверно · попытка ${wrong + 1} из ${CardAnswer.maxAttempts}'
            : null,
        border: const OutlineInputBorder(borderRadius: _radius),
      ),
    );
  }
}

/// «Подсказка» and «Проверить» or «Показать».
class _Actions extends StatelessWidget {
  const new({required this.owner});

  final AnswerInput owner;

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
              onPressed: owner.onHint,
              icon: const Icon(Icons.lightbulb_outline),
              label: const _OneLine('Подсказка'),
            ),
          ),
        ),
        Flexible(
          child: ListenableBuilder(
            listenable: owner.controller,
            builder: (context, _) => _MainButton(owner: owner),
          ),
        ),
      ],
    );
  }
}

/// «Проверить» once something is typed, «Показать» before that.
class _MainButton extends StatelessWidget {
  const new({required this.owner});

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: 24),
  );

  final AnswerInput owner;

  @override
  Widget build(BuildContext context) {
    final typed = owner.controller.text;

    return typed.trim().isEmpty
        ? FilledButton.tonal(
            onPressed: owner.onReveal,
            style: _style,
            child: const _OneLine('Показать'),
          )
        : FilledButton(
            onPressed: () => owner.onSubmit(typed),
            style: _style,
            child: const _OneLine('Проверить'),
          );
  }
}

/// A button label that never wraps: when large text leaves no room, it gets
/// smaller instead of losing its end.
class _OneLine extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
  }
}

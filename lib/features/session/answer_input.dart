import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';

/// «Написать»: the answer field with the attempt («1 из 3») and «Проверить»
/// in it, then «Подсказка» for the next letter and the other ways to answer
/// (`docs/product/learning.md`, «Заучивание»). The keyboard «готово» checks
/// the answer too and keeps the keyboard open for the next attempt.
class AnswerInput extends StatelessWidget {
  const new({
    required this.controller,
    required this.task,
    required this.target,
    required this.wrongAttempts,
    required this.onSubmit,
    required this.onHint,
    required this.onMode,
    super.key,
  });

  final TextEditingController controller;

  /// What to write, in the empty field: «Напишите по-сербски».
  final String task;

  final AnswerTarget target;

  /// Wrong attempts so far: the field shows the error after the first.
  final int wrongAttempts;

  final ValueChanged<String> onSubmit;

  /// «Подсказка»: puts the next letter of the answer.
  final VoidCallback onHint;

  /// Another way to answer: «Выбрать» or «Показать».
  final ValueChanged<AnswerMode> onMode;

  @override
  Widget build(BuildContext context) {
    // Taps on the buttons belong to the field: the keyboard stays up.
    return TextFieldTapRegion(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          _Field(owner: this),
          _Actions(onHint: onHint, onMode: onMode),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const new({required this.owner});

  static const _border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
  );

  final AnswerInput owner;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return TextField(
      controller: owner.controller,
      autofocus: true,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.done,
      onEditingComplete: _submit,
      style: owner.target == AnswerTarget.serbian
          ? TextStyle(
              fontFamily: AppTheme.serbianFontFamily,
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            )
          : theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hint: _Task(owner.task),
        errorText: owner.wrongAttempts > 0
            ? 'Неверно — попробуйте ещё раз'
            : null,
        border: _border,
        contentPadding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        suffixIcon: _FieldEnd(
          attempt: owner.wrongAttempts + 1,
          onCheck: _submit,
        ),
      ),
    );
  }

  void _submit() => owner.onSubmit(owner.controller.text);
}

/// What to write, in the empty field; it shrinks rather than cuts off when
/// large text leaves no room.
class _Task extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        maxLines: 1,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// End of the field: the attempt and «Проверить» as a tick.
class _FieldEnd extends StatelessWidget {
  const new({required this.attempt, required this.onCheck});

  static const _label = 'Проверить';

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size.square(44),
    padding: EdgeInsets.zero,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
  );

  final int attempt;

  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const total = CardAnswer.maxAttempts;

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(
            '$attempt из $total',
            semanticsLabel: 'Попытка $attempt из $total',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Tooltip(
            message: _label,
            excludeFromSemantics: true,
            child: FilledButton(
              onPressed: onCheck,
              style: _style,
              child: const Icon(Icons.check, semanticLabel: _label),
            ),
          ),
        ],
      ),
    );
  }
}

/// «Подсказка», «Выбрать» and «Показать» in one row.
class _Actions extends StatelessWidget {
  const new({required this.onHint, required this.onMode});

  final VoidCallback onHint;

  final ValueChanged<AnswerMode> onMode;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      spacing: 6,
      children: [
        // Shares of the row by the length of the labels.
        Expanded(
          flex: 15,
          child: Tooltip(
            message: 'Подставить следующую букву',
            child: _Action(
              icon: Icons.lightbulb_outline,
              label: 'Подсказка',
              color: scheme.primary,
              onPressed: onHint,
            ),
          ),
        ),
        for (final (mode, flex) in const [
          (AnswerMode.choices, 13),
          (AnswerMode.reveal, 14),
        ])
          Expanded(
            flex: flex,
            child: _Action(
              icon: AnswerModeBar.iconOf(mode),
              label: AnswerModeBar.labelOf(mode),
              color: scheme.onSurface,
              onPressed: () => onMode(mode),
            ),
          ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;

  final String label;

  final Color color;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        backgroundColor: AppPalette.of(context).surface2,
        minimumSize: const Size.fromHeight(48),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        textStyle: const TextStyle(
          fontFamily: AppTheme.uiFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      // Shrinks rather than cuts off when large text leaves no room.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          spacing: 6,
          children: [Icon(icon, size: 18), Text(label, maxLines: 1)],
        ),
      ),
    );
  }
}

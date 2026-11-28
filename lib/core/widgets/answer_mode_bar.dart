import 'package:flutter/material.dart';

/// Three ways to answer a card: «Ввести», «Показать», «Варианты».
class AnswerModeBar extends StatelessWidget {
  const new({required this.onSelected, this.selected, super.key});

  final ValueChanged<AnswerMode> onSelected;

  /// Mode in use, highlighted; `null` when none is chosen yet.
  final AnswerMode? selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        for (final mode in AnswerMode.values)
          Expanded(
            child: _ModeButton(
              mode: mode,
              selected: mode == selected,
              onSelected: onSelected,
            ),
          ),
      ],
    );
  }
}

/// Way to answer a card in learning and review.
enum AnswerMode {
  /// Type the answer on the keyboard.
  typing('Ввести'),

  /// Reveal the card at once.
  reveal('Показать'),

  /// Pick one of four options.
  choices('Варианты');

  new(this.label);

  final String label;
}

class _ModeButton extends StatelessWidget {
  const new({
    required this.mode,
    required this.selected,
    required this.onSelected,
  });

  static final _style = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 8)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
  );

  final AnswerMode mode;

  final bool selected;

  final ValueChanged<AnswerMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final label = Text(mode.label, maxLines: 1, overflow: TextOverflow.fade);
    if (selected) {
      return FilledButton.tonal(
        onPressed: _select,
        style: _style,
        child: label,
      );
    }

    return OutlinedButton(onPressed: _select, style: _style, child: label);
  }

  void _select() => onSelected(mode);
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/reveal_button.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';

/// Ways to answer a closed card in learning and review.
///
/// Before a way is chosen ([selected] is `null`) the card offers to recall
/// the word silently: «Показать ответ» large, «Написать» and «Выбрать»
/// under it. Once a way is chosen, the three are segments «Написать /
/// Выбрать / Показать» with the chosen one ticked.
class AnswerModeBar extends StatelessWidget {
  const new({required this.onSelected, this.selected, super.key});

  final ValueChanged<AnswerMode> onSelected;

  /// Way in use; `null` when none is chosen yet.
  final AnswerMode? selected;

  /// Name of [mode] on its button.
  static String labelOf(AnswerMode mode) => switch (mode) {
    AnswerMode.typing => 'Написать',
    AnswerMode.choices => 'Выбрать',
    AnswerMode.reveal => 'Показать',
  };

  static IconData iconOf(AnswerMode mode) => switch (mode) {
    AnswerMode.typing => Icons.keyboard_outlined,
    AnswerMode.choices => Icons.format_list_bulleted,
    AnswerMode.reveal => Icons.visibility_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final mode = selected;

    return mode == null
        ? _Start(onSelected: onSelected)
        : _Segments(selected: mode, onSelected: onSelected);
  }
}

/// «Показать ответ» with «Написать» and «Выбрать» under it.
class _Start extends StatelessWidget {
  const new({required this.onSelected});

  static final ButtonStyle _style = OutlinedButton.styleFrom(
    minimumSize: const Size.fromHeight(48),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    shape: const StadiumBorder(),
  );

  final ValueChanged<AnswerMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        RevealButton(
          title: 'Показать ответ',
          subtitle: 'вспомнили про себя — проверьте',
          onPressed: () => onSelected(AnswerMode.reveal),
        ),
        Row(
          spacing: 10,
          children: [
            for (final mode in const [AnswerMode.typing, AnswerMode.choices])
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onSelected(mode),
                  style: _style.copyWith(
                    foregroundColor: WidgetStatePropertyAll(color),
                  ),
                  icon: Icon(AnswerModeBar.iconOf(mode), size: 20),
                  label: Text(AnswerModeBar.labelOf(mode), maxLines: 1),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The three ways as segments, the chosen one ticked.
class _Segments extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  static const _style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 48)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  final AnswerMode selected;

  final ValueChanged<AnswerMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AnswerMode>(
      segments: [
        for (final mode in AnswerMode.values)
          ButtonSegment(
            value: mode,
            icon: Icon(AnswerModeBar.iconOf(mode), size: 18),
            // Shrinks rather than cuts off when large text leaves no room.
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(AnswerModeBar.labelOf(mode), maxLines: 1),
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (modes) => onSelected(modes.single),
      style: _style.copyWith(
        side: WidgetStatePropertyAll(
          BorderSide(color: AppPalette.of(context).outline),
        ),
      ),
    );
  }
}

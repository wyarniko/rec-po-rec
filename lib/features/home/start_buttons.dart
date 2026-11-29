import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Buttons that start a session: «Смешанный режим» first, then «Новые
/// слова» and «Повторение · N».
class StartButtons extends StatelessWidget {
  const new({required this.dueWords, required this.newWords, super.key});

  /// Words due for review now.
  final int dueWords;

  /// New words the next portion takes.
  final int newWords;

  /// The caption of «Смешанный режим»: review first, then new words
  /// (`docs/product/learning.md`, «Принято по умолчанию», 3).
  static String mixedCaption({required int due, required int fresh}) {
    final freshText = '$fresh ${plural(fresh, 'новое', 'новых', 'новых')}';

    return switch ((due > 0, fresh > 0)) {
      (true, true) => 'Сначала $due на повторение, затем $freshText',
      (true, false) => '$due на повторение, новых слов нет',
      (false, true) => 'Повторять нечего — сразу $freshText',
      (false, false) => 'Ни повторений, ни новых слов',
    };
  }

  static void _open(BuildContext context, SessionMode mode) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => SessionScreen(mode: mode)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        _MixedButton(
          caption: mixedCaption(due: dueWords, fresh: newWords),
          onPressed: () => _open(context, SessionMode.mixed),
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: _TonalButton(
                label: 'Новые слова',
                onPressed: () => _open(context, SessionMode.newWords),
              ),
            ),
            Expanded(
              child: _TonalButton(
                label: dueWords > 0 ? 'Повторение · $dueWords' : 'Повторение',
                onPressed: () => _open(context, SessionMode.review),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TonalButton extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// The large «Смешанный режим» button with a play icon and a caption.
class _MixedButton extends StatelessWidget {
  const new({required this.caption, required this.onPressed});

  final String caption;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(68),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      ),
      child: Row(
        spacing: 14,
        children: [
          const Icon(Icons.play_arrow_rounded, size: 28),
          Expanded(child: _MixedLabel(caption)),
        ],
      ),
    );
  }
}

class _MixedLabel extends StatelessWidget {
  const new(this.caption);

  final String caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        const Text('Смешанный режим', style: TextStyle(fontSize: 17)),
        Text(
          caption,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

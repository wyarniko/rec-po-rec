import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';

/// Top row of the session screen: close, how far the step has gone, and
/// undo of the last grade while there is one. The buttons are glass over the
/// backdrop (ADR 0005); only the still backdrop is behind them, so the glass
/// is not blurred: the frame budget of the screen belongs to the card under
/// the finger.
///
/// Without [progress] — the part of the session has no card — the row shows
/// [title] instead of the bar.
class SessionTopBar extends StatelessWidget {
  const new({
    required this.title,
    required this.onClose,
    this.progress,
    this.onUndo,
    super.key,
  });

  /// Heading without a card: «Новые слова», «Повторение», «Занятие».
  final String title;

  final SessionProgress? progress;

  final VoidCallback onClose;

  /// `null` hides undo: there is nothing to undo.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final step = progress;

    return SizedBox(
      height: GlassIconButton.size,
      child: Row(
        spacing: 12,
        children: [
          GlassIconButton(
            onPressed: onClose,
            icon: Icons.close,
            tooltip: 'Закончить занятие',
            blur: false,
          ),
          Expanded(child: step == null ? _Title(title) : _Progress(step)),
          if (onUndo == null)
            // The title stays in the middle; the bar runs to the edge.
            SizedBox(width: step == null ? GlassIconButton.size : 0)
          else
            GlassIconButton(
              onPressed: onUndo,
              icon: Icons.undo,
              tooltip: 'Отменить последнюю оценку',
              blur: false,
            ),
        ],
      ),
    );
  }
}

/// Cards of the step done out of all; the label says it in words to a
/// screen reader: «Повторено 4 из 16».
typedef SessionProgress = ({int done, int total, String label});

class _Title extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 17),
      ),
    );
  }
}

/// The bar and «4 / 16».
class _Progress extends StatelessWidget {
  const new(this.progress);

  final SessionProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (:done, :total, :label) = progress;

    return Semantics(
      label: label,
      container: true,
      excludeSemantics: true,
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 6,
              borderRadius: const BorderRadius.all(Radius.circular(3)),
              color: theme.colorScheme.primary,
              backgroundColor: AppPalette.of(context).outline,
            ),
          ),
          Text(
            '$done / $total',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

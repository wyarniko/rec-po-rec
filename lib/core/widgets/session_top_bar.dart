import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Top row of the session screen: close, the tabs «Новые слова · N» and
/// «Повторение · N», and undo of the last swipe.
class SessionTopBar extends StatelessWidget {
  const new({
    required this.tab,
    required this.newWordsCount,
    required this.reviewCount,
    required this.onClose,
    this.onTabSelected,
    this.onUndo,
    super.key,
  });

  final SessionTab tab;

  /// Cards left in selection and learning.
  final int newWordsCount;

  /// Cards left in review.
  final int reviewCount;

  final VoidCallback onClose;

  /// `null` makes the tabs read-only.
  final ValueChanged<SessionTab>? onTabSelected;

  /// `null` disables undo: there is nothing to undo.
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close),
          tooltip: 'Закрыть',
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _Tabs(
            tab: tab,
            labels: (
              'Новые слова · $newWordsCount',
              'Повторение · $reviewCount',
            ),
            onSelected: onTabSelected,
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          onPressed: onUndo,
          icon: const Icon(Icons.undo),
          tooltip: 'Отменить',
        ),
      ],
    );
  }
}

/// Tab of the session: new words (selection and learning) or review.
enum SessionTab { newWords, review }

class _Tabs extends StatelessWidget {
  const new({
    required this.tab,
    required this.labels,
    required this.onSelected,
  });

  static const _radius = BorderRadius.all(Radius.circular(999));

  final SessionTab tab;

  /// Labels of the new words tab and the review tab.
  final (String, String) labels;

  final ValueChanged<SessionTab>? onSelected;

  @override
  Widget build(BuildContext context) {
    final select = onSelected;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface2,
        borderRadius: _radius,
      ),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Row(
          children: [
            for (final (value, label) in [
              (SessionTab.newWords, labels.$1),
              (SessionTab.review, labels.$2),
            ])
              Expanded(
                child: _Tab(
                  label: label,
                  selected: value == tab,
                  onTap: select == null ? null : () => select(value),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const new({required this.label, required this.selected, this.onTap});

  final String label;

  final bool selected;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // An unselected tab takes the color of the segment behind it.
    final background = selected
        ? scheme.surfaceContainerLowest
        : AppPalette.of(context).surface2;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: background,
        borderRadius: _Tabs._radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: _Tabs._radius,
          child: SizedBox(
            height: 44,
            child: Center(
              child: _TabLabel(
                label,
                color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Label that shrinks to fit a narrow tab instead of wrapping.
class _TabLabel extends StatelessWidget {
  const new(this.label, {required this.color});

  final String label;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          label,
          maxLines: 1,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
        ),
      ),
    );
  }
}

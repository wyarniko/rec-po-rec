import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';

/// Top row of the session screen: close, the heading, and undo of the last
/// grade.
///
/// The heading is two tabs «Повторение» and «Новые» only when both parts
/// of the session have cards; the tab not on screen shows how many. With
/// one part the heading is [title].
class SessionTopBar extends StatelessWidget {
  const new({
    required this.title,
    required this.tab,
    required this.newWordsCount,
    required this.reviewCount,
    required this.onClose,
    this.onTabSelected,
    this.onUndo,
    super.key,
  });

  /// Heading without tabs: «Новые слова», «Повторение», «Занятие».
  final String title;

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

  /// Both parts have cards: the tabs are shown.
  bool get showsTabs => newWordsCount > 0 && reviewCount > 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close),
          tooltip: 'Закончить занятие',
        ),
        Expanded(
          child: showsTabs
              ? _Tabs(
                  tab: tab,
                  labels: (
                    _label('Повторение', reviewCount, SessionTab.review),
                    _label('Новые', newWordsCount, SessionTab.newWords),
                  ),
                  onSelected: onTabSelected,
                )
              : _Title(title),
        ),
        IconButton(
          onPressed: onUndo,
          icon: const Icon(Icons.undo),
          tooltip: 'Отменить последнюю оценку',
        ),
      ],
    );
  }

  String _label(String name, int count, SessionTab of) =>
      of == tab ? name : '$name · $count';
}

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

class _Tabs extends StatelessWidget {
  const new({
    required this.tab,
    required this.labels,
    required this.onSelected,
  });

  static const _radius = BorderRadius.all(Radius.circular(999));

  final SessionTab tab;

  /// Labels of the review tab and the new words tab.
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
              (SessionTab.review, labels.$1),
              (SessionTab.newWords, labels.$2),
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

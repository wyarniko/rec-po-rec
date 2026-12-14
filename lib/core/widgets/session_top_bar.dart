import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_icon_button.dart';
import 'package:rec_po_rec/core/widgets/glass_lens_row.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';

/// Top row of the session screen: close, the heading, and undo of the last
/// grade, as glass floating over the backdrop (ADR 0005). Only the still
/// backdrop is behind it, so the glass is not blurred: the frame budget of
/// the screen belongs to the card under the finger.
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
      spacing: 8,
      children: [
        GlassIconButton(
          onPressed: onClose,
          icon: Icons.close,
          tooltip: 'Закончить занятие',
          blur: false,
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
        GlassIconButton(
          onPressed: onUndo,
          icon: Icons.undo,
          tooltip: 'Отменить последнюю оценку',
          blur: false,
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

  final SessionTab tab;

  /// Labels of the review tab and the new words tab.
  final (String, String) labels;

  final ValueChanged<SessionTab>? onSelected;

  @override
  Widget build(BuildContext context) {
    final select = onSelected;

    return GlassSurface(
      blur: false,
      child: SizedBox(
        height: GlassIconButton.size,
        child: GlassLensRow(
          selected: tab == SessionTab.review ? 0 : 1,
          children: [
            for (final (value, label) in [
              (SessionTab.review, labels.$1),
              (SessionTab.newWords, labels.$2),
            ])
              _Tab(
                label: label,
                selected: value == tab,
                onTap: select == null ? null : () => select(value),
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

    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Center(
          child: _TabLabel(
            label,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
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
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          label,
          maxLines: 1,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_lens_row.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';

/// A destination of the [GlassTabBar].
@immutable
class GlassTab {
  const new({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;

  final IconData icon;

  final IconData selectedIcon;
}

/// The tab bar: a capsule of glass that floats over the bottom of the
/// screen, with the content scrolling under it (ADR 0005). The selected
/// tab sits in a lens that flows from tab to tab.
class GlassTabBar extends StatelessWidget {
  const new({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  /// Height of the capsule.
  static const double height = 66;

  /// Gap between the capsule and the sides of the screen.
  static const double margin = 16;

  final List<GlassTab> tabs;

  final int selectedIndex;

  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewPaddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(margin, 0, margin, bottom + 12),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        child: GlassSurface(
          child: SizedBox(
            height: height,
            child: GlassLensRow(
              selected: selectedIndex,
              children: [
                for (final (index, tab) in tabs.indexed)
                  _TabButton(
                    tab: tab,
                    index: index,
                    count: tabs.length,
                    selected: index == selectedIndex,
                    onTap: () => onSelected(index),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const new({
    required this.tab,
    required this.index,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final GlassTab tab;

  final int index;

  final int count;

  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;

    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      hint: 'Вкладка ${index + 1} из $count',
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        customBorder: const StadiumBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 2,
          children: [
            Icon(selected ? tab.selectedIcon : tab.icon, color: color),
            Text(
              tab.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

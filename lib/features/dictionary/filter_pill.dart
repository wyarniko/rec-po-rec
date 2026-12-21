import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// One option of a row of filters where exactly one is chosen: tonal when
/// on, with a hairline when off. [icon] and its color tell states apart.
class FilterPill extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.iconColor,
    super.key,
  });

  final String label;

  final bool selected;

  final VoidCallback onSelected;

  final IconData? icon;

  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final glyph = icon;

    return ChoiceChip(
      avatar: glyph == null ? null : Icon(glyph, size: 18, color: iconColor),
      label: Text(label),
      labelStyle: TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
      ),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerLowest,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected
              ? scheme.secondaryContainer
              : AppPalette.of(context).outline,
        ),
      ),
    );
  }
}

/// Filters in one line that scrolls sideways when they do not fit; it
/// reaches the edges of the screen. A filter chosen before the row appears
/// is scrolled into view.
class FilterPillRow extends StatefulWidget {
  const new({required this.children, super.key});

  final List<FilterPill> children;

  @override
  State<FilterPillRow> createState() => _FilterPillRowState();
}

class _FilterPillRowState extends State<FilterPillRow> {
  final GlobalKey _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showChosen());
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [
          for (final pill in widget.children)
            KeyedSubtree(key: pill.selected ? _chosen : null, child: pill),
        ],
      ),
    );
  }

  /// Moves the row alone: the page around it may scroll too.
  void _showChosen() {
    final chosen = _chosen.currentContext;
    final target = chosen?.findRenderObject();
    if (chosen == null || target == null) return;
    Scrollable.of(chosen).position
        .ensureVisible(target, alignment: 0.5)
        .ignore();
  }
}

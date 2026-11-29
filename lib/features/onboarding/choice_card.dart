import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// One option of a single choice on onboarding: a white card with a radio
/// button; the chosen card has a `primary` border.
///
/// Must sit under a `RadioGroup<T>`, which holds the chosen value.
class ChoiceCard<T> extends StatelessWidget {
  const new({
    required this.value,
    required this.selected,
    required this.onSelected,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    super.key,
  });

  final T value;

  final bool selected;

  final ValueChanged<T> onSelected;

  /// Content to the right of the radio button.
  final Widget child;

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final side = selected
        ? BorderSide(color: scheme.primary, width: 2)
        : BorderSide(color: AppPalette.of(context).outline);

    return Material(
      color: scheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: Panel.borderRadius,
        side: side,
      ),
      child: InkWell(
        onTap: _select,
        child: Padding(
          padding: padding,
          child: Row(
            spacing: 14,
            children: [
              _CompactRadio<T>(value),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }

  void _select() => onSelected(value);
}

/// The whole card is the tap target, so the radio can be small.
class _CompactRadio<T> extends StatelessWidget {
  const new(this.value);

  final T value;

  @override
  Widget build(BuildContext context) {
    return Radio<T>(
      value: value,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';

/// «+ Учить» or «✓ Учу»: whether new words of [category] come to
/// selection. Chosen, it is tonal with a check; otherwise outlined with a
/// plus (UX audit, D3).
class CategoryLearnToggle extends StatelessWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final chosen = store.settings.selectedCategoryIds.contains(category.id);

    // One node for a screen reader: «Учу, Первые слова», on or off.
    return MergeSemantics(
      child: Semantics(
        toggled: chosen,
        hint: category.title,
        child: _ToggleButton(
          chosen: chosen,
          onPressed: () =>
              store.setCategorySelected(category.id, selected: !chosen),
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const new({required this.chosen, required this.onPressed});

  static const _style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 48)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  );

  static const String _font = AppTheme.uiFontFamily;

  static const WidgetStatePropertyAll<TextStyle> _chosenText =
      WidgetStatePropertyAll(
        TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w600),
      );

  static const WidgetStatePropertyAll<TextStyle> _text = WidgetStatePropertyAll(
    TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w500),
  );

  final bool chosen;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (chosen) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.check, size: 18),
        label: const Text('Учу'),
        style: _style
            .copyWith(textStyle: _chosenText)
            .merge(AppTheme.tonal(context)),
      );
    }
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Учить'),
      style: _style.copyWith(
        foregroundColor: WidgetStatePropertyAll(onSurface),
        textStyle: _text,
      ),
    );
  }
}

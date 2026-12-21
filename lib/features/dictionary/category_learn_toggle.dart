import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';

/// «+ Учить категорию» or «✓ Учу категорию»: whether new words of
/// [category] come to selection. Chosen, it is tonal with a check;
/// otherwise outlined with a plus (UX audit, D3).
class CategoryLearnToggle extends StatelessWidget {
  const new({required this.category, super.key});

  /// Shape and size of the buttons on the category screen.
  static const buttonStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 48)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  final Category category;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final chosen = store.settings.selectedCategoryIds.contains(category.id);

    // One node for a screen reader: «Учу категорию», on or off.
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

  final bool chosen;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (chosen) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.check, size: 18),
        label: const Text('Учу категорию'),
        style: CategoryLearnToggle.buttonStyle.merge(AppTheme.tonal(context)),
      );
    }

    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('Учить категорию'),
      style: CategoryLearnToggle.buttonStyle,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';

/// Whether new words of [category] come to selection: a filled check while
/// it is learned, a plus otherwise.
class CategoryLearnToggle extends StatelessWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final store = AppStoreScope.of(context);
    final chosen = store.settings.selectedCategoryIds.contains(category.id);

    // One node for a screen reader: «Учить, Первые слова», on or off.
    return MergeSemantics(
      child: Semantics(
        toggled: chosen,
        label: 'Учить',
        hint: category.title,
        child: IconButton(
          onPressed: () =>
              store.setCategorySelected(category.id, selected: !chosen),
          icon: Icon(chosen ? Icons.check_circle : Icons.add_circle_outline),
          color: chosen ? scheme.primary : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

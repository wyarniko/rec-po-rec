import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/field_decoration.dart';
import 'package:rec_po_rec/features/dictionary/sheet_list.dart';

/// A field «Категория» that opens a list of categories with «Новая
/// категория…» at the end.
class CategoryChooser extends StatelessWidget {
  const new({
    required this.selectedId,
    required this.onChanged,
    this.label = 'Категория',
    super.key,
  });

  final String selectedId;

  final ValueChanged<String> onChanged;

  final String label;

  /// Asks for a category, or for a new one to create; returns its id, or
  /// `null` when the person cancelled. [selectedId] is marked in the list.
  static Future<String?> pick(
    BuildContext context, {
    String? selectedId,
  }) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => _CategoryList(selectedId: selectedId),
    );
    if (chosen != _CategoryList.newCategory) return chosen;

    return context.mounted ? await CategoryActions.create(context) : null;
  }

  @override
  Widget build(BuildContext context) {
    final category = AppStoreScope.of(context).catalog.categoryById(selectedId);

    return InkWell(
      onTap: () => _choose(context),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: InputDecorator(
        decoration: FieldDecoration.of(
          context,
          label: label,
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(
          category?.title ?? 'Выберите категорию',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final id = await pick(context, selectedId: selectedId);
    if (id != null) onChanged(id);
  }
}

class _CategoryList extends StatelessWidget {
  const new({required this.selectedId});

  /// The value of «Новая категория…».
  static const newCategory = '';

  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final categories = AppStoreScope.of(context).catalog.categories;

    return SheetList(
      maxShare: 0.7,
      children: [
        for (final category in categories)
          _CategoryRow(category: category, selected: category.id == selectedId),
        const _NewCategoryRow(),
      ],
    );
  }
}

class _NewCategoryRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return ListTile(
      leading: Icon(Icons.add, color: primary),
      title: Text('Новая категория…', style: TextStyle(color: primary)),
      onTap: () => Navigator.of(context).pop(_CategoryList.newCategory),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const new({required this.category, required this.selected});

  final Category category;

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(category.title),
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () => Navigator.of(context).pop(category.id),
    );
  }
}

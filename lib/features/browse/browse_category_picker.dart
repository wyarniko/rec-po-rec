import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/sheet_list.dart';

/// Bottom sheet with a checkbox for each category; «Готово» returns the
/// chosen ids.
class BrowseCategoryPicker extends StatefulWidget {
  const new({required this.selected, super.key});

  final Set<String> selected;

  /// The chosen ids; `null` when the sheet was closed without «Готово».
  static Future<Set<String>?> show(
    BuildContext context, {
    required Set<String> selected,
  }) => showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => BrowseCategoryPicker(selected: selected),
  );

  @override
  State<BrowseCategoryPicker> createState() => _BrowseCategoryPickerState();
}

class _BrowseCategoryPickerState extends State<BrowseCategoryPicker> {
  final _chosen = <String>{};

  @override
  void initState() {
    super.initState();
    _chosen.addAll(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    final categories = AppStoreScope.of(context).catalog.categories;

    return SheetList(
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _chosen.isEmpty
              ? null
              : () => Navigator.of(context).pop({..._chosen}),
          child: const Text('Готово'),
        ),
      ),
      children: [
        for (final category in categories)
          CheckboxListTile(
            value: _chosen.contains(category.id),
            title: Text(category.title),
            onChanged: (value) => _toggle(category.id, chosen: value ?? false),
          ),
      ],
    );
  }

  void _toggle(String id, {required bool chosen}) => setState(() {
    if (chosen) {
      _chosen.add(id);
    } else {
      _chosen.remove(id);
    }
  });
}

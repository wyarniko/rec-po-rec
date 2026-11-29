import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// Categories to study, chosen right from «Новых слов нет».
class CategoryPickerSheet extends StatefulWidget {
  const new({required this.catalog, required this.selected, super.key});

  final WordCatalog catalog;

  final Set<String> selected;

  /// The chosen categories; `null` when the sheet was closed.
  static Future<Set<String>?> show(
    BuildContext context, {
    required WordCatalog catalog,
    required Set<String> selected,
  }) => showModalBottomSheet<Set<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) =>
        CategoryPickerSheet(catalog: catalog, selected: selected),
  );

  @override
  State<CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<CategoryPickerSheet> {
  static const _title = 'Учить из категорий';

  final _selected = <String>{};

  @override
  void initState() {
    super.initState();
    _selected.addAll(widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(_title, style: Theme.of(context).textTheme.titleLarge),
          ),
          Flexible(
            child: _CategoryList(
              catalog: widget.catalog,
              selected: _selected,
              onToggle: _toggle,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: FilledButton(
              onPressed: _selected.isEmpty ? null : _done,
              child: const Text('Готово'),
            ),
          ),
        ],
      ),
    );
  }

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _done() => Navigator.of(context).pop(_selected);
}

class _CategoryList extends StatelessWidget {
  const new({
    required this.catalog,
    required this.selected,
    required this.onToggle,
  });

  final WordCatalog catalog;

  final Set<String> selected;

  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          for (final category in catalog.categories)
            CheckboxListTile(
              value: selected.contains(category.id),
              onChanged: (_) => onToggle(category.id),
              title: Text(category.title),
              subtitle: Text(
                countOf(catalog.wordCount(category.id), wordForms),
              ),
            ),
        ],
      ),
    );
  }
}

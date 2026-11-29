import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/menu_row.dart';

/// The «⋮» menu of the dictionary: import, a new category, «Пролистать»,
/// the marked errors and, when there are any, the deleted built-in words.
class DictionaryMenuButton extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final hasHidden = AppStoreScope.of(context).catalog.hiddenWords.isNotEmpty;

    return PopupMenuButton<_MenuItem>(
      tooltip: 'Ещё',
      icon: const Icon(Icons.more_vert),
      onSelected: (item) => item.open(context),
      itemBuilder: (context) => [
        for (final item in _MenuItem.values)
          if (item != _MenuItem.hidden || hasHidden)
            PopupMenuItem(
              value: item,
              child: MenuRow(icon: item.icon, label: item.label),
            ),
      ],
    );
  }
}

enum _MenuItem {
  importFile('Импорт из файла', Icons.upload_file_outlined, openImport),
  newCategory(
    'Новая категория',
    Icons.create_new_folder_outlined,
    CategoryActions.create,
  ),
  browse('Пролистать', Icons.style_outlined, openBrowseSetup),
  errors('Помеченные ошибки', Icons.flag_outlined, openErrorReports),
  hidden('Скрытые слова', Icons.visibility_off_outlined, openHiddenWords);

  new(this.label, this.icon, this.open);

  final String label;

  final IconData icon;

  /// Opens what the item stands for.
  final Future<void> Function(BuildContext context) open;
}

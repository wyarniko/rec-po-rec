import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_action.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/menu_row.dart';

/// The category menu in the top bar of its word list.
class CategoryMenuButton extends StatelessWidget {
  const new({required this.category, super.key});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<CategoryAction>(
      tooltip: 'Действия с категорией',
      onSelected: (action) => _run(context, action),
      itemBuilder: (context) => [
        for (final action in CategoryActions.of(category))
          PopupMenuItem(
            value: action,
            child: MenuRow(icon: action.icon, label: action.label),
          ),
      ],
    );
  }

  Future<void> _run(BuildContext context, CategoryAction action) async {
    // The button leaves the tree with a deleted category: keep its route.
    final navigator = Navigator.of(context);
    final gone = await CategoryActions.run(context, category, action);
    if (gone) await navigator.maybePop();
  }
}

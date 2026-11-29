import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_action.dart';
import 'package:rec_po_rec/features/dictionary/category_editor_dialog.dart';
import 'package:rec_po_rec/features/dictionary/confirm_dialog.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';

/// The menu of a category (`docs/product/dictionary.md`, «Категории»):
/// «Сбросить прогресс» for every category; renaming, clearing and deleting
/// for the person's own ones.
abstract final class CategoryActions {
  static const Map<
    CategoryAction,
    Future<bool> Function(BuildContext, Category)
  >
  _handlers = {
    CategoryAction.reset: _reset,
    CategoryAction.rename: _rename,
    CategoryAction.clear: _clear,
    CategoryAction.delete: _delete,
  };

  /// Actions available for [category].
  static List<CategoryAction> of(Category category) =>
      category.isCustom ? CategoryAction.values : const [CategoryAction.reset];

  /// The menu as a bottom sheet, for a long press on the category.
  static Future<void> showSheet(BuildContext context, Category category) async {
    final action = await showModalBottomSheet<CategoryAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => _ActionSheet(category: category),
    );
    if (action != null && context.mounted) {
      await run(context, category, action);
    }
  }

  /// Runs [action] after asking for what it needs; returns whether the
  /// category is gone.
  static Future<bool> run(
    BuildContext context,
    Category category,
    CategoryAction action,
  ) => _handlers[action]!(context, category);

  /// Asks for the title and icon of a new own category and creates it;
  /// returns its id, or `null` when the person cancelled.
  static Future<String?> create(BuildContext context) async {
    final store = AppStoreScope.read(context);
    final draft = await CategoryEditorDialog.show(context);
    if (draft == null) return null;
    final id = await store.createCustomCategory(
      title: draft.title,
      iconName: draft.iconName,
    );

    return id;
  }

  static Future<bool> _reset(BuildContext context, Category category) async {
    final store = AppStoreScope.read(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Сбросить прогресс?',
      message:
          'Все слова категории «${category.title}» снова станут новыми, '
          'и в других категориях тоже: прогресс у слова общий.',
      confirmLabel: 'Сбросить',
    );
    if (confirmed) await store.resetCategoryProgress(category.id);

    return false;
  }

  static Future<bool> _rename(BuildContext context, Category category) async {
    final store = AppStoreScope.read(context);
    final draft = await CategoryEditorDialog.show(context, category: category);
    if (draft != null) {
      await store.saveCustomCategory(
        category.copyWith(title: draft.title, iconName: draft.iconName),
      );
    }

    return false;
  }

  static Future<bool> _clear(BuildContext context, Category category) async {
    final store = AppStoreScope.read(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Очистить категорию?',
      message:
          'Слова уйдут из категории «${category.title}». Свои слова, '
          'которые были только в ней, перейдут в «Свои слова».',
      confirmLabel: 'Очистить',
    );
    if (confirmed) await store.clearCategory(category.id);

    return false;
  }

  static Future<bool> _delete(BuildContext context, Category category) async {
    final store = AppStoreScope.read(context);
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Удалить категорию?',
      message:
          'Категория «${category.title}» исчезнет, слова останутся в '
          'словаре. Свои слова, которые были только в ней, перейдут в '
          '«Свои слова».',
      confirmLabel: 'Удалить',
    );
    if (confirmed) await store.deleteCustomCategory(category.id);

    return confirmed;
  }
}

class _ActionSheet extends StatelessWidget {
  const new({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              category.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final action in CategoryActions.of(category))
            ListTile(
              leading: Icon(action.icon),
              title: Text(action.label),
              onTap: () => Navigator.of(context).pop(action),
            ),
        ],
      ),
    );
  }
}

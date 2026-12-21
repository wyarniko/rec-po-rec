import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/category_overview.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/word_list_scaffold.dart';

/// The words of one category under its overview; search in it and the
/// category menu are in the top bar. Own categories and «Свои слова» can
/// take a new word.
class CategoryWordsScreen extends StatelessWidget {
  const new({required this.categoryId, super.key});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final catalog = AppStoreScope.of(context).catalog;
    final category = catalog.categoryById(categoryId);
    if (category == null) {
      return Scaffold(
        appBar: AppBar(leading: const ScreenBackButton()),
        body: const EmptyState(title: 'Такой категории больше нет'),
      );
    }
    final words = catalog.wordsIn(category.id);
    if (words.isEmpty) return _EmptyCategory(category: category);

    return WordListScaffold(
      title: category.title,
      words: words,
      header: CategoryOverview(category: category),
      actions: [
        IconButton(
          onPressed: () => openWordSearch(context, categoryId: categoryId),
          icon: const Icon(Icons.search),
          tooltip: 'Искать в категории',
        ),
        CategoryMenuButton(category: category),
      ],
      addButton: category.isOwn ? _AddButton(categoryId: categoryId) : null,
    );
  }
}

class _EmptyCategory extends StatelessWidget {
  const new({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final canAdd = category.isOwn;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        title: Text(category.title),
        actions: [CategoryMenuButton(category: category)],
      ),
      body: EmptyState(
        title: 'В категории пока нет слов',
        message: canAdd ? 'Добавьте своё слово или импортируйте файл.' : null,
        actionLabel: canAdd ? 'Добавить слово' : null,
        onAction: () => openNewWord(context, categoryId: category.id),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const new({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => openNewWord(context, categoryId: categoryId),
      icon: const Icon(Icons.add),
      label: const Text('Добавить слово'),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/dictionary/word_list_tile.dart';

/// The words of one category with their states; the category menu is in
/// the top bar. Own categories and «Свои слова» can take a new word.
class CategoryWordsScreen extends StatelessWidget {
  const new({required this.categoryId, super.key});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final category = AppStoreScope.of(context).catalog.categoryById(categoryId);
    if (category == null) {
      return Scaffold(
        appBar: AppBar(leading: const ScreenBackButton()),
        body: const EmptyState(title: 'Такой категории больше нет'),
      );
    }
    final canAdd = category.isCustom || category.id == Category.customWordsId;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        title: Text(category.title),
        actions: [CategoryMenuButton(category: category)],
      ),
      floatingActionButton: canAdd ? _AddButton(categoryId: categoryId) : null,
      body: _WordList(category: category, canAdd: canAdd),
    );
  }
}

class _WordList extends StatelessWidget {
  const new({required this.category, required this.canAdd});

  final Category category;

  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final words = store.catalog.wordsIn(category.id);
    if (words.isEmpty) {
      return EmptyState(
        title: 'В категории пока нет слов',
        message: canAdd ? 'Добавьте своё слово или импортируйте файл.' : null,
        actionLabel: canAdd ? 'Добавить слово' : null,
        onAction: () => openNewWord(context, categoryId: category.id),
      );
    }
    final memorized = store.memorizedCount(words);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
      itemCount: words.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => index == 0
          ? SectionLabel(
              '${RussianPlural.words(words.length)} · запомнено $memorized',
              padding: const EdgeInsetsDirectional.only(start: 4, top: 4),
            )
          : WordListTile(word: words[index - 1]),
    );
  }
}

class _AddButton extends StatelessWidget {
  const new({required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FloatingActionButton.extended(
      onPressed: () => openNewWord(context, categoryId: categoryId),
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      icon: const Icon(Icons.add),
      label: const Text('Добавить слово'),
    );
  }
}

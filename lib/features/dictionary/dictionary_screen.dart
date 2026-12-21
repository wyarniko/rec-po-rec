import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/features/dictionary/add_sheet.dart';
import 'package:rec_po_rec/features/dictionary/category_cards.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/category_tile.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';
import 'package:rec_po_rec/features/dictionary/my_words_card.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/dictionary/studying_section.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Словарь» tab: the title with the «⋮» menu, the search field, «Мои
/// слова» by state, «Учу сейчас», own words and categories, all categories
/// from simple to hard, and «Добавить», which opens [AddSheet]. The bottom
/// navigation comes from the shell.
class DictionaryScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppStoreScope.of(context).isReady) return const SizedBox.shrink();

    // The scaffold hides the padding of the floating tab bar from the
    // button, so it is read here.
    final bar = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      floatingActionButton: _AddButton(bar: bar),
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleBar(),
          Expanded(child: _Content()),
        ],
      ),
    );
  }
}

/// The blocks of the tab, from what the person learns to the whole
/// dictionary.
class _Content extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final bar = MediaQuery.paddingOf(context).bottom;
    final catalog = AppStoreScope.of(context).catalog;
    final sections = CategorySection.split(catalog.categories);

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 96 + bar),
      children: [
        const DictionarySearchBar(),
        const SizedBox(height: 16),
        const MyWordsCard(),
        const SizedBox(height: 12),
        const StudyingSection(),
        // Until there is something of one's own, «Добавить» is enough.
        if (_hasOwn(catalog))
          _Categories(
            title: 'Свои',
            sections: [...sections.where((section) => section.isOwn)],
          ),
        _Categories(
          title: 'Все категории · от простого к сложному',
          sections: [...sections.where((section) => !section.isOwn)],
        ),
      ],
    );
  }

  static bool _hasOwn(WordCatalog catalog) => catalog.categories.any(
    (category) =>
        category.isCustom ||
        category.isOwn && catalog.wordCount(category.id) > 0,
  );
}

class _Categories extends StatelessWidget {
  const new({required this.title, required this.sections});

  final String title;

  final List<CategorySection> sections;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          title,
          padding: const EdgeInsetsDirectional.fromSTEB(4, 24, 0, 8),
        ),
        CategoryCards(
          sections: sections,
          rowOf: (category) => CategoryTile(category: category),
        ),
      ],
    );
  }
}

/// «Словарь» and the «⋮» menu, as the titles of the other tabs.
class _TitleBar extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const ScreenTitle('Словарь', trailing: DictionaryMenuButton());
  }
}

class _AddButton extends StatelessWidget {
  const new({required this.bar});

  /// Height of the floating tab bar over the screen.
  final double bar;

  @override
  Widget build(BuildContext context) {
    // Clear of the floating tab bar.
    return Padding(
      padding: EdgeInsets.only(bottom: bar),
      child: FloatingActionButton.extended(
        onPressed: () => AddSheet.show(context),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}

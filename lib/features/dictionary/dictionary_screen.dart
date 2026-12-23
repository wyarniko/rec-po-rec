import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/add_sheet.dart';
import 'package:rec_po_rec/features/dictionary/category_cards.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';

/// The «Словарь» tab: the title with «Добавить», which opens [AddSheet],
/// and the «⋮» menu, the search field, the categories being learned and the
/// rest from simple to hard. The bottom navigation comes from the shell.
class DictionaryScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppStoreScope.of(context).isReady) return const SizedBox.shrink();

    return const Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleBar(),
          Expanded(child: _Categories()),
        ],
      ),
    );
  }
}

/// The search field, then the categories.
class _Categories extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: const [
        DictionarySearchBar(),
        SizedBox(height: 8),
        CategoryCards(),
      ],
    );
  }
}

/// «Словарь», «Добавить» and the «⋮» menu, as the titles of the other tabs.
class _TitleBar extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Словарь',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            IconButton(
              onPressed: () => AddSheet.show(context),
              icon: const Icon(Icons.add),
              tooltip: 'Добавить',
            ),
            const DictionaryMenuButton(),
          ],
        ),
      ),
    );
  }
}

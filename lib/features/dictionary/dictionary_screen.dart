import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/category_cards.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';

/// The «Словарь» tab: search at the top, categories from simple to hard
/// with the «учить» checkboxes, own words and categories at the bottom and
/// «Добавить слово». The bottom navigation comes from the shell.
class DictionaryScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppStoreScope.of(context).isReady) return const SizedBox.shrink();

    return Scaffold(
      floatingActionButton: const _AddWordButton(),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
          children: const [
            DictionarySearchBar(),
            _CategoriesHeader(),
            CategoryCards(),
          ],
        ),
      ),
    );
  }
}

class _CategoriesHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 16, 0, 6),
      child: Row(
        children: [
          const Expanded(
            child: SectionLabel('Категории · от простого к сложному'),
          ),
          SizedBox(
            width: 48,
            child: Text(
              'Учить',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddWordButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FloatingActionButton.extended(
      onPressed: () => openNewWord(context),
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      icon: const Icon(Icons.add),
      label: const Text('Добавить слово'),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/add_sheet.dart';
import 'package:rec_po_rec/features/dictionary/category_cards.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';

/// The «Словарь» tab: the title with the «⋮» menu, the search field, the
/// categories from simple to hard with «+ Учить / ✓ Учу», own words and
/// categories at the bottom, and «Добавить», which opens [AddSheet]. The
/// bottom navigation comes from the shell.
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
    final bar = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 96 + bar),
      children: const [
        DictionarySearchBar(),
        SectionLabel(
          'Категории · от простого к сложному',
          padding: EdgeInsetsDirectional.fromSTEB(4, 20, 0, 8),
        ),
        CategoryCards(),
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

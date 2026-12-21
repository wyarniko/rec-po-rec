import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/word_list_scaffold.dart';

/// «Все слова» of the dictionary; [state] is chosen in the filter at the
/// start, from a number in «Мои слова».
class AllWordsScreen extends StatelessWidget {
  const new({this.state, super.key});

  final LearningState? state;

  @override
  Widget build(BuildContext context) {
    final catalog = AppStoreScope.of(context).catalog;

    return WordListScaffold(
      title: 'Все слова',
      words: catalog.words,
      initialState: state,
      actions: [
        IconButton(
          onPressed: () => openWordSearch(context),
          icon: const Icon(Icons.search),
          tooltip: 'Искать в словаре',
        ),
      ],
      onBrowse: (state) => openBrowseSetup(
        context,
        states: state == null ? null : {state},
        categoryIds: {for (final category in catalog.categories) category.id},
      ),
    );
  }
}

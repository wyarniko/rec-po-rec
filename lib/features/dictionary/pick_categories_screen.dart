import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/scroll_edge_fade.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_cards.dart';
import 'package:rec_po_rec/features/dictionary/category_check_tile.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/new_words_left.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';

/// «Что учить»: the categories new words come from, ticked in one place.
/// «Готово» saves the choice, «✕» leaves it as it was.
class PickCategoriesScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<PickCategoriesScreen> createState() => _PickCategoriesScreenState();
}

class _PickCategoriesScreenState extends State<PickCategoriesScreen> {
  Set<String>? _picked;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final picked = _picked ?? store.settings.selectedCategoryIds;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton.close(),
        title: const Text('Что учить'),
      ),
      body: ScrollEdgeFade(
        child: _Choices(picked: picked, onToggle: _toggle),
      ),
      bottomNavigationBar: _DoneBar(picked: picked, onDone: _save),
    );
  }

  void _toggle(String categoryId) {
    final current =
        _picked ?? AppStoreScope.read(context).settings.selectedCategoryIds;
    setState(() {
      _picked = current.contains(categoryId)
          ? ({...current}..remove(categoryId))
          : {...current, categoryId};
    });
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final picked = _picked;
    if (picked != null) {
      await AppStoreScope.read(context).selectCategories(picked);
    }
    navigator.pop();
  }
}

class _Choices extends StatelessWidget {
  const new({required this.picked, required this.onToggle});

  final Set<String> picked;

  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final next = _nextInOrder(store);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: MutedText(
            'Новые слова приходят на отбор только из отмеченных категорий. '
            'Уже начатые слова никуда не денутся.',
            fontSize: 14,
          ),
        ),
        CategoryCards(
          sections: CategorySection.split(store.catalog.categories),
          rowOf: (category) => CategoryCheckTile(
            category: category,
            checked: picked.contains(category.id),
            isNext: category.id == next?.id,
            onToggle: () => onToggle(category.id),
          ),
        ),
      ],
    );
  }

  /// The first built-in category that is not ticked and still has new
  /// words: what to take after the ones studied now.
  Category? _nextInOrder(AppStore store) => store.catalog.categories
      .where(
        (category) =>
            !category.isOwn &&
            !picked.contains(category.id) &&
            store.newWordsIn({category.id}) > 0,
      )
      .firstOrNull;
}

/// «Выбрано 3 категории · 19 новых слов, на 2 дня» over «Готово».
class _DoneBar extends StatelessWidget {
  const new({required this.picked, required this.onDone});

  final Set<String> picked;

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              _summary(AppStoreScope.of(context)),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            FilledButton(onPressed: onDone, child: const Text('Готово')),
          ],
        ),
      ),
    );
  }

  String _summary(AppStore store) {
    // A deleted category may linger in the settings: it is not counted.
    final count = store.catalog.categories
        .where((category) => picked.contains(category.id))
        .length;
    if (count == 0) return 'Без категорий новые слова не приходят';
    final categories = RussianPlural.categories(count);
    final fresh = store.newWordsIn(picked);
    if (fresh == 0) return '$categories · новых слов нет';
    final days = NewWordsLeft.daysText(fresh, store.settings.dailyGoal);

    return '$categories · ${NewWordsLeft.count(fresh)}, на $days';
  }
}

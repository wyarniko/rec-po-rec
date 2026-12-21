import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// A category with a checkbox in «Что учить»: «45 слов · новых 3». The
/// next one to take is marked. A built-in category without words cannot be
/// ticked, only unticked.
class CategoryCheckTile extends StatelessWidget {
  const new({
    required this.category,
    required this.checked,
    required this.isNext,
    required this.onToggle,
    super.key,
  });

  final Category category;

  final bool checked;

  /// The next category from simple to hard.
  final bool isNext;

  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final total = store.catalog.wordCount(category.id);
    final canToggle = total > 0 || category.isOwn || checked;

    return CheckboxListTile(
      value: checked,
      onChanged: canToggle ? (_) => onToggle() : null,
      controlAffinity: ListTileControlAffinity.leading,
      minTileHeight: 60,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(
        category.title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      subtitle: total == 0 && !category.isOwn
          ? const Text('скоро')
          : _Counts(
              total: total,
              fresh: store.newWordsIn({category.id}),
              isNext: isNext,
            ),
    );
  }
}

class _Counts extends StatelessWidget {
  const new({required this.total, required this.fresh, required this.isNext});

  final int total;

  final int fresh;

  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Text.rich(
      TextSpan(
        text: '${RussianPlural.words(total)} · новых $fresh',
        children: [
          if (isNext)
            TextSpan(
              text: ' · следующая по порядку',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
    );
  }
}

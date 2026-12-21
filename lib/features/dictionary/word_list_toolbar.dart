import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/dictionary/word_sort.dart';

/// Over the words of a list: their order, and «Пролистать» and «Выбрать»
/// when the list offers them.
class WordListToolbar extends StatelessWidget {
  const new({
    required this.sort,
    required this.sorts,
    required this.onSort,
    this.onBrowse,
    this.onPick,
    super.key,
  });

  final WordSort sort;

  /// Orders that make sense for the shown words.
  final List<WordSort> sorts;

  final ValueChanged<WordSort> onSort;

  /// Opens «Пролистать» with the shown words.
  final VoidCallback? onBrowse;

  /// Starts picking words.
  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: _SortMenu(sort: sort, sorts: sorts, onSort: onSort),
              ),
            ),
            if (onBrowse != null)
              IconButton(
                onPressed: onBrowse,
                icon: const Icon(Icons.style_outlined),
                tooltip: 'Пролистать',
              ),
            if (onPick != null)
              TextButton(onPressed: onPick, child: const Text('Выбрать')),
          ],
        ),
      ),
    );
  }
}

class _SortMenu extends StatelessWidget {
  const new({required this.sort, required this.sorts, required this.onSort});

  final WordSort sort;

  final List<WordSort> sorts;

  final ValueChanged<WordSort> onSort;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<WordSort>(
      tooltip: 'Порядок слов',
      initialValue: sort,
      onSelected: onSort,
      itemBuilder: (context) => [
        for (final option in sorts)
          CheckedPopupMenuItem(
            value: option,
            checked: option == sort,
            child: Text(option.label),
          ),
      ],
      child: _SortLabel(sort.label),
    );
  }
}

/// «↕ По порядку словаря».
class _SortLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(Icons.swap_vert, size: 20, color: muted),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: muted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

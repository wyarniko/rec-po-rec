import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_menu_button.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';

/// The search pill at the top of the dictionary: a tap opens the search;
/// the menu on its right holds import, «Пролистать» and the marked errors.
class DictionarySearchBar extends StatelessWidget {
  const new({super.key});

  static const hint = 'Слово или перевод';

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surface2,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: const SizedBox(
        height: 56,
        child: Row(
          children: [
            Expanded(child: _OpenSearch()),
            DictionaryMenuButton(),
            SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _OpenSearch extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      label: 'Поиск по словарю',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => openWordSearch(context),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16),
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.search, color: muted),
              Expanded(
                child: Text(
                  DictionarySearchBar.hint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(color: muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

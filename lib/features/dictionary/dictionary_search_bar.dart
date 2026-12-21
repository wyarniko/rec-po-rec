import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';

/// The search field under the title of the dictionary: a tap opens the
/// search.
class DictionarySearchBar extends StatelessWidget {
  const new({super.key});

  static const hint = 'Найти слово или перевод';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Поиск по словарю',
      onTap: () => openWordSearch(context),
      excludeSemantics: true,
      // A control, so glass; only the backdrop is behind it.
      child: GlassSurface(
        blur: false,
        elevated: false,
        child: Material(
          type: MaterialType.transparency,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openWordSearch(context),
            child: const SizedBox(height: 56, child: _Hint()),
          ),
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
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
    );
  }
}

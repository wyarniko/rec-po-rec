import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/category_tile.dart';
import 'package:rec_po_rec/features/dictionary/dashed_outline.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// The categories of the dictionary from simple to hard, as cards: runs of
/// categories, collapsible groups and, at the bottom, own categories with
/// «Свои слова» and «Новая категория».
class CategoryCards extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final sections = CategorySection.split(
      AppStoreScope.of(context).catalog.categories,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        for (final section in sections) _SectionCard(section: section),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const new({required this.section});

  final CategorySection section;

  @override
  Widget build(BuildContext context) {
    if (section.isGroup) return _GroupCard(section: section);
    final tiles = [
      for (final category in section.categories)
        CategoryTile(category: category),
    ];
    if (!section.isOwn) return _Card(child: _Divided(tiles));

    return DashedOutline(
      color: AppPalette.of(context).outline,
      child: _Card(child: _Divided([...tiles, const _NewCategoryRow()])),
    );
  }
}

/// White card with rounded corners that clips the ripples of its rows.
class _Card extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Rows with hairlines between them.
class _Divided extends StatelessWidget {
  const new(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = Divider(
      height: 1,
      indent: 16,
      color: AppPalette.of(context).surface2,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) line,
          child,
        ],
      ],
    );
  }
}

/// A group of related categories that opens and closes. It starts open
/// when one of its categories is chosen for study.
class _GroupCard extends StatefulWidget {
  const new({required this.section});

  final CategorySection section;

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  bool? _expanded;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final categories = widget.section.categories;
    final expanded =
        _expanded ??
        categories.any(
          (category) =>
              store.settings.selectedCategoryIds.contains(category.id),
        );

    return _Card(
      child: _Divided([
        _GroupHeader(
          section: widget.section,
          expanded: expanded,
          onTap: () => setState(() => _expanded = !expanded),
        ),
        if (expanded)
          for (final category in categories)
            CategoryTile(category: category, indented: true),
      ]),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const new({
    required this.section,
    required this.expanded,
    required this.onTap,
  });

  static const _titleStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  final CategorySection section;

  final bool expanded;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(section.groupTitle!, style: _titleStyle),
                      MutedText(_subtitle(AppStoreScope.of(context))),
                    ],
                  ),
                ),
                Icon(expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// «2 категории · 65 слов» when open, «В магазине, В кафе · 60 слов»
  /// when closed.
  String _subtitle(AppStore store) {
    final categories = section.categories;
    final words = {
      for (final category in categories)
        for (final word in store.catalog.wordsIn(category.id)) word.id,
    };
    final head = expanded
        ? RussianPlural.categories(categories.length)
        : categories.map((category) => category.title).join(', ');

    return '$head · ${RussianPlural.words(words.length)}';
  }
}

/// «Новая категория» at the bottom of the own categories.
class _NewCategoryRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: () => CategoryActions.create(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 12,
            children: [
              Icon(Icons.add, color: primary),
              Text(
                'Новая категория',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

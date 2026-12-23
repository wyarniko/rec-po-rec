import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/category_tile.dart';

/// The categories of the dictionary as cards: «Учу», the ones new words come
/// from, then the rest from simple to hard — runs of categories, collapsible
/// groups and, at the bottom, own categories with «Свои слова». A new
/// category is made under «Добавить».
class CategoryCards extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final chosen = store.settings.selectedCategoryIds;
    final all = store.catalog.categories;
    final learned = [...all.where((category) => chosen.contains(category.id))];
    final rest = CategorySection.split([
      ...all.where((category) => !chosen.contains(category.id)),
    ]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (learned.isNotEmpty) ...[
          const _Heading('Учу'),
          _TilesCard(categories: learned),
          if (rest.isNotEmpty) const _Heading('Ещё'),
        ],
        for (final section in rest) _SectionCard(section: section),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 2),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const new({required this.section});

  final CategorySection section;

  @override
  Widget build(BuildContext context) {
    final title = section.groupTitle;

    return title == null
        ? _TilesCard(categories: section.categories)
        : _GroupCard(
            key: ValueKey(title),
            title: title,
            categories: section.categories,
          );
  }
}

class _TilesCard extends StatelessWidget {
  const new({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: _Divided([
        for (final category in categories) CategoryTile(category: category),
      ]),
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

/// A group of related categories that opens and closes.
class _GroupCard extends StatefulWidget {
  const new({required this.title, required this.categories, super.key});

  final String title;

  final List<Category> categories;

  @override
  State<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<_GroupCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: _Divided([
        _GroupHeader(
          title: widget.title,
          expanded: _expanded,
          onTap: () => setState(() => _expanded = !_expanded),
        ),
        if (_expanded)
          for (final category in widget.categories)
            CategoryTile(category: category, indented: true),
      ]),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const new({required this.title, required this.expanded, required this.onTap});

  static const _titleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  final String title;

  final bool expanded;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      expanded: expanded,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              spacing: 12,
              children: [
                Expanded(child: Text(title, style: _titleStyle)),
                Icon(expanded ? Icons.expand_less : Icons.expand_more),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

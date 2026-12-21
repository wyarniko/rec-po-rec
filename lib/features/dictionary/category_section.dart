import 'package:flutter/foundation.dart' hide Category;
import 'package:rec_po_rec/domain/model/category.dart';

/// One card of the category list: a run of built-in categories without a
/// group, a named group, or the person's own categories with «Свои слова».
@immutable
class CategorySection {
  const new({required this.categories, this.groupTitle, this.isOwn = false});

  final List<Category> categories;

  /// Name of the group; `null` for a plain run.
  final String? groupTitle;

  /// Own categories and «Свои слова».
  final bool isOwn;

  /// Splits [categories], in catalog order, into cards. Built-in categories
  /// keep their order: consecutive ones without a group share a card, a
  /// group gathers its categories where the first of them stands. Own
  /// categories and «Свои слова» close the list.
  static List<CategorySection> split(List<Category> categories) {
    final drafts = <_Draft>[];
    final groups = <String, _Draft>{};
    for (final category in categories.where((category) => !category.isOwn)) {
      _draftFor(category, drafts, groups).items.add(category);
    }
    final own = [...categories.where((category) => category.isOwn)];

    return List.unmodifiable([
      for (final draft in drafts)
        CategorySection(
          categories: List.unmodifiable(draft.items),
          groupTitle: draft.group,
        ),
      if (own.isNotEmpty)
        CategorySection(categories: List.unmodifiable(own), isOwn: true),
    ]);
  }

  static _Draft _draftFor(
    Category category,
    List<_Draft> drafts,
    Map<String, _Draft> groups,
  ) {
    final group = category.groupTitle;
    if (group != null) return groups[group] ??= _added(drafts, _Draft(group));
    final last = drafts.lastOrNull;

    return last != null && last.group == null
        ? last
        : _added(drafts, _Draft(null));
  }

  static _Draft _added(List<_Draft> drafts, _Draft draft) {
    drafts.add(draft);

    return draft;
  }
}

class _Draft {
  new(this.group);

  final String? group;

  final items = <Category>[];
}

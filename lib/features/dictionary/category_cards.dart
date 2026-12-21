import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_section.dart';
import 'package:rec_po_rec/features/dictionary/divided_rows.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';

/// Categories as cards, one per [CategorySection]: runs of categories and
/// groups under their names, all open.
class CategoryCards extends StatelessWidget {
  const new({required this.sections, required this.rowOf, super.key});

  final List<CategorySection> sections;

  /// The row of a category: a link in the dictionary, a checkbox in «Что
  /// учить».
  final Widget Function(Category category) rowOf;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        for (final section in sections)
          RoundedPanel(
            child: DividedRows(
              caption: section.groupTitle,
              children: [
                for (final category in section.categories) rowOf(category),
              ],
            ),
          ),
      ],
    );
  }
}

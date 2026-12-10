import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/home/home_row.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// The form counter (ADR 0004): «Формы: 12 на повторении» with those due
/// today. Form cards are counted apart from words.
class FormsRow extends StatelessWidget {
  const new({required this.reviewing, required this.dueToday, super.key});

  /// Form cards on review.
  final int reviewing;

  /// Form cards due by the end of today.
  final int dueToday;

  @override
  Widget build(BuildContext context) {
    return HomeRow(
      icon: Icons.short_text,
      title: 'Формы: $reviewing на повторении',
      subtitle: subtitleOf(dueToday),
    );
  }

  /// «Сегодня ждут 3 формы» or «Сегодня формы не ждут».
  static String subtitleOf(int dueToday) => dueToday == 0
      ? 'Сегодня формы не ждут'
      : 'Сегодня ${plural(dueToday, 'ждёт', 'ждут', 'ждут')} '
            '${countText(dueToday, 'форма', 'формы', 'форм')}';
}

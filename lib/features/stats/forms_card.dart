import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/stats_card_title.dart';

/// «Формы» on the statistics screen (ADR 0004): form cards on review and
/// those due today, counted apart from words.
class FormsCard extends StatelessWidget {
  const new({required this.reviewing, required this.dueToday, super.key});

  final int reviewing;

  final int dueToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          StatsCardTitle('Формы', trailing: Text('сегодня ждут: $dueToday')),
          Text(
            '${countText(reviewing, 'форма', 'формы', 'форм')} на повторении',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/home/home_row.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/home/time_until.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Ещё 7 слов — через 3 часа · около 13:00 придут на повторение»: the next
/// wave of review. Shown only when one is scheduled.
class NextReviewRow extends StatelessWidget {
  const new({
    required this.review,
    required this.nextAt,
    required this.now,
    super.key,
  });

  final ReviewOutlook review;

  /// When the next wave comes: [ReviewOutlook.nextAt] when it is set.
  final DateTime nextAt;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final words = review.nextWords;
    final count = wordsText(words);
    final verb = plural(words, 'придёт', 'придут', 'придут');
    // «Ещё» while other words are waiting already.
    final what = review.dueWords > 0 ? 'Ещё $count' : count;

    return HomeRow(
      icon: Icons.schedule,
      title: '$what — ${timeUntilText(nextAt.difference(now))}',
      subtitle: '${aroundTimeText(nextAt, now)} $verb на повторение',
    );
  }
}

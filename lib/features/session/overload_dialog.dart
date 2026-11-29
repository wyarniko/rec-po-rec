import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/session/goal_done_view.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';

/// The overload warning, once a day after 30 new words
/// (`docs/product/learning.md`, «Цель дня и перегруз»): it warns, it does
/// not forbid.
class OverloadDialog extends StatelessWidget {
  const new({required this.memorized, required this.reviews, super.key});

  /// New words memorized today.
  final int memorized;

  /// Reviews this gives by the end of tomorrow.
  final int reviews;

  /// Whether the person chose «Закончить на сегодня».
  static Future<bool> show(
    BuildContext context, {
    required int memorized,
    required int reviews,
  }) async {
    final finish = await showDialog<bool>(
      context: context,
      builder: (context) =>
          OverloadDialog(memorized: memorized, reviews: reviews),
    );

    return finish ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final words = countOf(memorized, GoalDoneView.newWordForms);

    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: palette.falseFriend),
      title: Text('$words за день'),
      content: Text(
        'Сегодня вы запомнили $words. Завтра это даст примерно '
        '${countOf(reviews, reviewForms)}.\n\n'
        'Можно продолжать: ограничений нет. Это предупреждение больше не '
        'появится сегодня.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Закончить на сегодня'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Продолжить'),
        ),
      ],
    );
  }
}

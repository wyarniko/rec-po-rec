import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/home/goal_line.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/home/open_session.dart';
import 'package:rec_po_rec/features/home/time_until.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «На сегодня всё»: nothing to review or learn now. Says when the next
/// words come to review and offers one tonal action: «Ещё 5 новых слов»
/// while the selected categories have new words, otherwise choosing more
/// categories.
class DoneCard extends StatelessWidget {
  const new({required this.plan, this.onChooseCategories, super.key});

  final HomePlan plan;

  /// Opens the «Словарь» tab, where categories are chosen.
  final VoidCallback? onChooseCategories;

  @override
  Widget build(BuildContext context) {
    final reached = plan.progress.targetReached;

    return Panel(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          _Title(
            reached
                ? 'Цель выполнена, повторять нечего'
                : 'Повторять нечего, новых слов в выбранных категориях нет',
          ),
          GoalLine(progress: plan.progress),
          _NextReview(plan),
          _Action(plan: plan, onChooseCategories: onChooseCategories),
        ],
      ),
    );
  }
}

/// A check mark, «На сегодня всё» and why.
class _Title extends StatelessWidget {
  const new(this.reason);

  final String reason;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      spacing: 14,
      children: [
        const _CheckCircle(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'На сегодня всё',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Text(
                reason,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A check mark in the «знаю» colors.
class _CheckCircle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SizedBox.square(
      dimension: 48,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.knowContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check, color: palette.know),
      ),
    );
  }
}

/// «7 слов придут на повторение через 3 часа — около 13:00.», or what to
/// do when no new words are left.
class _NextReview extends StatelessWidget {
  const new(this.plan);

  final HomePlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final review = plan.review;
    final nextAt = review.nextAt;
    final style = theme.textTheme.bodyLarge;
    if (nextAt == null) {
      return Text(
        plan.extraWords > 0
            ? 'Повторений пока не запланировано.'
            : 'Добавьте категории — из них придут новые слова.',
        style: style,
      );
    }
    final now = AppStoreScope.of(context).now();
    final words = review.nextWords;
    final verb = plural(words, 'придёт', 'придут', 'придут');

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${wordsText(words)} $verb на повторение '),
          TextSpan(
            text: timeUntilText(nextAt.difference(now)),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: ' — ${aroundTimeText(nextAt, now)}.'),
        ],
      ),
      style: style,
    );
  }
}

/// «Ещё 5 новых слов» raises today's target and opens new words; without
/// new words, «Выбрать категории».
class _Action extends StatelessWidget {
  const new({required this.plan, required this.onChooseCategories});

  final HomePlan plan;

  final VoidCallback? onChooseCategories;

  @override
  Widget build(BuildContext context) {
    final extra = plan.extraWords;
    if (extra == 0) {
      return FilledButton.tonal(
        onPressed: onChooseCategories,
        style: AppTheme.tonal(context),
        child: const Text('Выбрать категории'),
      );
    }

    return FilledButton.tonalIcon(
      onPressed: () => _more(context),
      style: AppTheme.tonal(context),
      icon: const Icon(Icons.add),
      label: Text(
        'Ещё ${countText(extra, 'новое слово', 'новых слова', 'новых слов')}',
      ),
    );
  }

  void _more(BuildContext context) {
    AppStoreScope.read(context).addExtraPortion();
    openSession(context, SessionMode.newWords);
  }
}
